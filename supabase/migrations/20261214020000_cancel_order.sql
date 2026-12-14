-- T08.4. cancel_order returns stock while the window is open, then applies BR-20.
-- Warn and pause counts come from app_settings. A paused restaurant can still cancel.

alter table public.restaurants
  add column cancellation_lifted_at timestamptz;

comment on column public.restaurants.cancellation_lifted_at is
  'Set when an admin lifts a pause. Cancellations before this time do not count (BR-20).';

insert into public.app_settings (key, value)
values
  ('restaurant_cancel_warn_count', '3'::jsonb),
  ('restaurant_cancel_suspend_count', '5'::jsonb),
  ('restaurant_cancel_period_days', '30'::jsonb);

-- A decrease of quantity_reserved is cancel_order giving stock back. The API
-- roles cannot update that column. Other listing edits stay blocked while paused.
create or replace function public.validate_listing()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  min_discount numeric;
  stock_return boolean := false;
begin
  if tg_op = 'UPDATE' then
    stock_return := new.quantity_reserved < old.quantity_reserved
      and new.id is not distinct from old.id
      and new.restaurant_id is not distinct from old.restaurant_id
      and new.date is not distinct from old.date
      and new.name is not distinct from old.name
      and new.category_id is not distinct from old.category_id
      and new.original_price is not distinct from old.original_price
      and new.discounted_price is not distinct from old.discounted_price
      and new.quantity is not distinct from old.quantity
      and new.photo_path is not distinct from old.photo_path
      and new.status is not distinct from old.status
      and new.copied_from_id is not distinct from old.copied_from_id;
  end if;

  if stock_return then
    if new.quantity < new.quantity_reserved then
      raise exception using
        errcode = 'P0001',
        message = 'SI021',
        detail = jsonb_build_object('reserved', new.quantity_reserved)::text;
    end if;

    new.updated_at := public.app_now();
    return new;
  end if;

  perform public._reject_suspended_listing(new.restaurant_id);

  if new.date is distinct from public.app_today() then
    raise exception using errcode = 'P0001', message = 'listing_date';
  end if;

  min_discount := (public.setting('min_discount') #>> '{}')::numeric;
  if new.discounted_price > new.original_price * (1 - min_discount) then
    raise exception using
      errcode = 'P0001',
      message = 'SI020',
      detail = jsonb_build_object('min_discount', public.setting('min_discount'))::text;
  end if;

  if new.quantity < new.quantity_reserved then
    raise exception using
      errcode = 'P0001',
      message = 'SI021',
      detail = jsonb_build_object('reserved', new.quantity_reserved)::text;
  end if;

  if new.status = 'live'
    and not exists (
      select 1
      from public.pickup_windows
      where pickup_windows.restaurant_id = new.restaurant_id
        and pickup_windows.date = public.app_today()
    )
  then
    raise exception using errcode = 'P0001', message = 'window_not_set';
  end if;

  new.updated_at := public.app_now();
  return new;
end;
$$;

create or replace function public.restaurant_cancel_count(p_restaurant uuid)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select count(*)::integer
  from public.orders
  join public.restaurants
    on restaurants.id = orders.restaurant_id
  where orders.restaurant_id = p_restaurant
    and orders.status = 'cancelled'
    and orders.cancelled_at is not null
    and orders.cancelled_at > coalesce(
      restaurants.cancellation_lifted_at,
      '-infinity'::timestamptz
    )
    and orders.cancelled_at >= public.app_now() - make_interval(
      days => (public.setting('restaurant_cancel_period_days') #>> '{}')::integer
    );
$$;

revoke all on function public.restaurant_cancel_count(uuid) from public, anon, authenticated;

create or replace function public.cancel_order(
  order_id uuid,
  reason text,
  note text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  clean_reason text := lower(btrim(coalesce(cancel_order.reason, '')));
  clean_note text := nullif(btrim(coalesce(cancel_order.note, '')), '');
  picked public.orders;
  window_end timestamptz;
  restaurant_name text;
  stock_returned boolean := false;
  warn_count integer;
  suspend_count integer;
  cancels integer;
begin
  if caller is null
    or (
      public.app_role() is distinct from 'restaurant'
      and not public.is_admin()
    )
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if clean_reason not in ('sold_out', 'closing_early', 'customer_request', 'other')
    or (clean_reason = 'other' and clean_note is null)
    or (
      clean_reason = 'customer_request'
      and public.app_role() is distinct from 'admin'
    )
  then
    raise exception using errcode = 'P0001', message = 'SI040';
  end if;

  select *
  into picked
  from public.orders
  where orders.id = cancel_order.order_id
  for update;

  if not found then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if public.app_role() is distinct from 'admin'
    and picked.restaurant_id is distinct from public.my_restaurant_id()
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if picked.status is distinct from 'reserved' then
    raise exception using
      errcode = 'P0001',
      message = 'SI041',
      detail = jsonb_build_object('status', picked.status)::text;
  end if;

  select pickup_windows.ends_at
  into window_end
  from public.pickup_windows
  where pickup_windows.id = picked.pickup_window_id;

  if public.app_now() < window_end then
    perform 1
    from public.listings
    where listings.id in (
      select order_items.listing_id
      from public.order_items
      where order_items.order_id = picked.id
    )
    order by listings.id
    for update;

    update public.listings
    set quantity_reserved = listings.quantity_reserved - items.quantity
    from public.order_items as items
    where items.order_id = picked.id
      and listings.id = items.listing_id;

    stock_returned := true;
  end if;

  update public.orders
  set
    status = 'cancelled',
    cancel_reason = clean_reason::public.cancel_reason,
    cancel_note = clean_note,
    cancelled_by = caller,
    cancelled_at = public.app_now()
  where orders.id = picked.id;

  select restaurants.name
  into restaurant_name
  from public.restaurants
  where restaurants.id = picked.restaurant_id
  for update;

  if picked.customer_id is not null then
    insert into public.outbox (channel, recipient_user_id, template, payload)
    values
      (
        'push',
        picked.customer_id,
        'order_cancelled',
        jsonb_build_object(
          'restaurant', restaurant_name,
          'reason', clean_reason,
          'order_id', picked.id,
          'route', '/orders/' || picked.id::text
        )
      ),
      (
        'email',
        picked.customer_id,
        'order_cancellation',
        jsonb_build_object(
          'restaurant', restaurant_name,
          'reason', clean_reason,
          'note', clean_note,
          'items', coalesce((
            select jsonb_agg(jsonb_build_object(
              'name', items.name,
              'quantity', items.quantity,
              'line_total', items.line_total
            ) order by items.name)
            from public.order_items as items
            where items.order_id = picked.id
          ), '[]'::jsonb),
          'order_id', picked.id,
          'explore_route', '/explore'
        )
      );
  end if;

  warn_count := (public.setting('restaurant_cancel_warn_count') #>> '{}')::integer;
  suspend_count := (public.setting('restaurant_cancel_suspend_count') #>> '{}')::integer;
  if warn_count is null or suspend_count is null then
    raise exception using message = 'restaurant cancellation settings are missing';
  end if;

  cancels := public.restaurant_cancel_count(picked.restaurant_id);
  if cancels >= suspend_count then
    update public.restaurants
    set status = 'suspended', updated_at = public.app_now()
    where restaurants.id = picked.restaurant_id;
  end if;

  return jsonb_build_object(
    'order_id', picked.id,
    'status', 'cancelled',
    'stock_returned', stock_returned
  );
end;
$$;

revoke all on function public.cancel_order(uuid, text, text) from public, anon;
grant execute on function public.cancel_order(uuid, text, text) to authenticated;

create or replace function public.admin_set_restaurant_status(
  restaurant_id uuid,
  status public.restaurant_status
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  update public.restaurants
  set
    status = admin_set_restaurant_status.status,
    cancellation_lifted_at = case
      when admin_set_restaurant_status.status = 'active' then public.app_now()
      else restaurants.cancellation_lifted_at
    end,
    updated_at = public.app_now()
  where restaurants.id = admin_set_restaurant_status.restaurant_id;

  if not found then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'set_restaurant_status',
    'restaurant',
    admin_set_restaurant_status.restaurant_id,
    jsonb_build_object('status', admin_set_restaurant_status.status)
  );
end;
$$;

revoke all on function public.admin_set_restaurant_status(uuid, public.restaurant_status)
  from public, anon;
grant execute on function public.admin_set_restaurant_status(uuid, public.restaurant_status)
  to authenticated;

create or replace function public.today_summary()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  restaurant uuid;
  restaurant_status public.restaurant_status;
  today date;
  window_row public.pickup_windows;
  window_json jsonb;
  warn_count integer;
  suspend_count integer;
  cancels integer;
  cancellation_warning boolean := false;
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select restaurants.id, restaurants.status
  into restaurant, restaurant_status
  from public.restaurants
  where restaurants.user_id = caller;

  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  today := public.app_today();

  select *
  into window_row
  from public.pickup_windows
  where pickup_windows.restaurant_id = restaurant
    and pickup_windows.date = today;

  if found then
    window_json := jsonb_build_object(
      'id', window_row.id,
      'starts_at', window_row.starts_at,
      'ends_at', window_row.ends_at
    );
  end if;

  warn_count := (public.setting('restaurant_cancel_warn_count') #>> '{}')::integer;
  suspend_count := (public.setting('restaurant_cancel_suspend_count') #>> '{}')::integer;
  cancels := public.restaurant_cancel_count(restaurant);
  cancellation_warning := restaurant_status = 'active'
    and warn_count is not null
    and suspend_count is not null
    and cancels >= warn_count
    and cancels < suspend_count;

  return jsonb_build_object(
    'status', restaurant_status,
    'support_email', public.setting('support_email') #>> '{}',
    'cancellation_warning', cancellation_warning,
    'date', today,
    'window', window_json,
    'live_listings', (
      select count(*)
      from public.listings
      where listings.restaurant_id = restaurant
        and listings.date = today
        and listings.status = 'live'
    ),
    'items_left', (
      select coalesce(sum(listings.quantity - listings.quantity_reserved), 0)
      from public.listings
      where listings.restaurant_id = restaurant
        and listings.date = today
        and listings.status = 'live'
    ),
    'reserved', (
      select count(*)
      from public.orders
      join public.pickup_windows
        on pickup_windows.id = orders.pickup_window_id
      where orders.restaurant_id = restaurant
        and pickup_windows.date = today
        and orders.status = 'reserved'
    ),
    'collected', (
      select count(*)
      from public.orders
      join public.pickup_windows
        on pickup_windows.id = orders.pickup_window_id
      where orders.restaurant_id = restaurant
        and pickup_windows.date = today
        and orders.status = 'collected'
    )
  );
end;
$$;
