-- T05.9. A listing is visible only while it can still be reserved (BM-06).

create or replace function public.restaurant_is_active(p_restaurant_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.restaurants
    where restaurants.id = p_restaurant_id
      and restaurants.status = 'active'
  );
$$;

comment on function public.restaurant_is_active(uuid) is
  'True when the restaurant status is active. Listing actions are blocked otherwise (BM-12).';

create or replace function public.listing_is_visible(listing public.listings)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select
    listing.status = 'live'
    and listing.date = public.app_today()
    and listing.quantity > listing.quantity_reserved
    and exists (
      select 1
      from public.pickup_windows
      where pickup_windows.restaurant_id = listing.restaurant_id
        and pickup_windows.date = public.app_today()
        and pickup_windows.ends_at > public.app_now()
    )
    and public.is_open_now(listing.restaurant_id)
    and public.restaurant_is_active(listing.restaurant_id);
$$;

comment on function public.listing_is_visible(public.listings) is
  'Live, today, stock left, today''s window still open, restaurant open now and active.';

revoke all on function public.restaurant_is_active(uuid) from public, anon;
grant execute on function public.restaurant_is_active(uuid) to authenticated;
revoke all on function public.listing_is_visible(public.listings) from public, anon;
grant execute on function public.listing_is_visible(public.listings) to authenticated;

-- Badges follow the same predicate. Sold out still wins when nothing is left.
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
  today date;
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select restaurants.id
  into restaurant
  from public.restaurants
  where restaurants.user_id = caller;

  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  today := public.app_today();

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
            when listings.status = 'live'
              and public.listing_is_visible(listings) then 'live'
            else 'hidden'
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
