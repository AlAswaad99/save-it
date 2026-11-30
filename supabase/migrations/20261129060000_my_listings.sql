-- T05.7. Today's listings for the restaurant, with the badge the list shows (BM-05, BM-06).

create or replace function public.my_listings()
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
  open_now boolean;
  window_end timestamptz;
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
  open_now := public.is_open_now(restaurant);

  select pickup_windows.ends_at
  into window_end
  from public.pickup_windows
  where pickup_windows.restaurant_id = restaurant
    and pickup_windows.date = today;

  return coalesce(
    (
      select jsonb_agg(row_to_json(items) order by items.created_at)
      from (
        select
          listings.id,
          listings.name,
          listings.category_id,
          listings.original_price,
          listings.discounted_price,
          listings.quantity,
          listings.quantity_reserved,
          listings.photo_path,
          listings.status,
          listings.created_at,
          case
            when listings.status = 'draft' then 'draft'
            when listings.quantity <= listings.quantity_reserved then 'sold_out'
            when restaurant_status = 'suspended'
              or window_end is null
              or window_end <= public.app_now()
              or not open_now
              then 'hidden'
            else 'live'
          end as badge
        from public.listings
        where listings.restaurant_id = restaurant
          and listings.date = today
          and listings.status <> 'removed'
      ) as items
    ),
    '[]'::jsonb
  );
end;
$$;

comment on function public.my_listings() is
  'Today''s listings for the signed-in restaurant, with draft, live, sold_out, or hidden.';

revoke all on function public.my_listings() from public, anon;
grant execute on function public.my_listings() to authenticated;
