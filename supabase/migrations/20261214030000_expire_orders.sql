-- T08.5. Expire reserved orders after the window, then warn or suspend the customer.
-- A suspension stays until an admin lifts it (BR-10). Counts come from app_settings.

create or replace function public.refresh_customer_status(customer uuid)
returns public.customer_status
language plpgsql
security definer
set search_path = public
as $$
declare
  current_status public.customer_status;
  lifted timestamptz;
  warn_count integer;
  warn_days integer;
  suspend_count integer;
  suspend_days integer;
  recent_warn integer;
  recent_suspend integer;
  next_status public.customer_status;
begin
  select profiles.status, profiles.suspension_lifted_at
  into current_status, lifted
  from public.profiles
  where profiles.id = refresh_customer_status.customer
  for update;

  if not found then
    return null;
  end if;

  -- BR-10. The rolling counts do not end a suspension.
  if current_status = 'suspended' then
    return 'suspended';
  end if;

  warn_count := (public.setting('noshow_warn_count') #>> '{}')::integer;
  warn_days := (public.setting('noshow_warn_period_days') #>> '{}')::integer;
  suspend_count := (public.setting('noshow_suspend_count') #>> '{}')::integer;
  suspend_days := (public.setting('noshow_suspend_period_days') #>> '{}')::integer;

  select
    count(*) filter (
      where orders.expired_at >= public.app_now() - make_interval(days => warn_days)
    ),
    count(*) filter (
      where orders.expired_at >= public.app_now() - make_interval(days => suspend_days)
    )
  into recent_warn, recent_suspend
  from public.orders
  where orders.customer_id = refresh_customer_status.customer
    and orders.status = 'expired'
    and orders.expired_at is not null
    and orders.expired_at > coalesce(lifted, '-infinity'::timestamptz);

  if recent_suspend >= suspend_count then
    next_status := 'suspended';
  elsif recent_warn >= warn_count then
    next_status := 'warned';
  else
    next_status := 'active';
  end if;

  if next_status is distinct from current_status then
    update public.profiles
    set
      status = next_status,
      status_changed_at = public.app_now()
    where profiles.id = refresh_customer_status.customer;
  end if;

  return next_status;
end;
$$;

revoke all on function public.refresh_customer_status(uuid) from public, anon, authenticated;

create or replace function public.expire_orders()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  expired_count integer := 0;
  customers uuid[];
  customer uuid;
begin
  with expired as (
    update public.orders
    set
      status = 'expired',
      expired_at = public.app_now()
    from public.pickup_windows
    where orders.pickup_window_id = pickup_windows.id
      and orders.status = 'reserved'
      and pickup_windows.ends_at < public.app_now()
    returning orders.id, orders.customer_id, orders.restaurant_id
  ),
  queued as (
    insert into public.outbox (channel, recipient_user_id, template, payload)
    select
      'push',
      expired.customer_id,
      'order_expired',
      jsonb_build_object(
        'restaurant', restaurants.name,
        'order_id', expired.id,
        'route', '/orders/' || expired.id::text
      )
    from expired
    join public.restaurants
      on restaurants.id = expired.restaurant_id
    where expired.customer_id is not null
    returning recipient_user_id
  )
  select
    (select count(*) from expired),
    (
      select coalesce(array_agg(distinct queued.recipient_user_id), '{}'::uuid[])
      from queued
    )
  into expired_count, customers;

  foreach customer in array customers loop
    perform public.refresh_customer_status(customer);
  end loop;

  return expired_count;
end;
$$;

revoke all on function public.expire_orders() from public, anon, authenticated;

select cron.schedule(
  'expire_orders',
  '*/5 * * * *',
  $$select public.expire_orders()$$
);

create or replace function public.admin_set_customer_status(
  user_id uuid,
  action text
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

  if admin_set_customer_status.action not in ('suspend', 'lift') then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if admin_set_customer_status.action = 'suspend' then
    update public.profiles
    set
      status = 'suspended',
      status_changed_at = public.app_now()
    where profiles.id = admin_set_customer_status.user_id
      and profiles.role = 'customer';
  else
    update public.profiles
    set
      status = 'active',
      suspension_lifted_at = public.app_now(),
      status_changed_at = public.app_now()
    where profiles.id = admin_set_customer_status.user_id
      and profiles.role = 'customer';
  end if;

  if not found then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'set_customer_status',
    'profile',
    admin_set_customer_status.user_id,
    jsonb_build_object('action', admin_set_customer_status.action)
  );
end;
$$;

revoke all on function public.admin_set_customer_status(uuid, text) from public, anon;
grant execute on function public.admin_set_customer_status(uuid, text) to authenticated;
