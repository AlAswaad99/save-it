-- T05.10. A suspended restaurant cannot change listings. Orders stay readable (BM-12).

create or replace function public._reject_suspended_listing(p_restaurant_id uuid)
returns void
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if public.app_role() is distinct from 'restaurant' then
    return;
  end if;

  if p_restaurant_id is null or public.restaurant_is_active(p_restaurant_id) then
    return;
  end if;

  raise exception using
    errcode = 'P0001',
    message = 'SI013',
    detail = jsonb_build_object(
      'support_email', public.setting('support_email') #>> '{}'
    )::text;
end;
$$;

revoke all on function public._reject_suspended_listing(uuid) from public, anon, authenticated;

create or replace function public.validate_listing()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  min_discount numeric;
begin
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

create or replace function public.validate_listing_tag()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  restaurant uuid;
  target uuid := coalesce(new.listing_id, old.listing_id);
begin
  select listings.restaurant_id
  into restaurant
  from public.listings
  where listings.id = target;

  perform public._reject_suspended_listing(restaurant);
  return coalesce(new, old);
end;
$$;

create trigger listing_tags_validate
  before insert or update or delete on public.listing_tags
  for each row
  execute function public.validate_listing_tag();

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

  return jsonb_build_object(
    'status', restaurant_status,
    'support_email', public.setting('support_email') #>> '{}',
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
