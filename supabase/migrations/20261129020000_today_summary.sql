-- T05.2. Today's counts for the restaurant home screen (BM-02).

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

comment on function public.today_summary() is
  'Today in Asia/Dubai: window, live listings, items left, reserved and collected orders.';

revoke all on function public.today_summary() from public, anon;
grant execute on function public.today_summary() to authenticated;
