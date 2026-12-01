-- T06.4. Restaurant page data for guests and customers (CA-08).

create or replace function public.restaurant_detail(restaurant_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  result jsonb;
  today date := public.app_today();
begin
  select jsonb_build_object(
    'id', restaurants.id,
    'name', restaurants.name,
    'logo_url', restaurants.logo_path,
    'address', restaurants.address,
    'phone', restaurants.phone,
    'area_name', areas.name,
    'lat', extensions.st_y(restaurants.location::extensions.geometry),
    'lng', extensions.st_x(restaurants.location::extensions.geometry),
    'opens_at', to_char(opening_hours.opens_at, 'HH24:MI'),
    'closes_at', to_char(opening_hours.closes_at, 'HH24:MI'),
    'is_closed', coalesce(opening_hours.is_closed, true),
    'window_start', pickup_windows.starts_at,
    'window_end', pickup_windows.ends_at
  )
  into result
  from public.restaurants
  join public.areas on areas.id = restaurants.area_id
  left join public.opening_hours
    on opening_hours.restaurant_id = restaurants.id
    and opening_hours.weekday = extract(dow from today)::int
  left join public.pickup_windows
    on pickup_windows.restaurant_id = restaurants.id
    and pickup_windows.date = today
  where restaurants.id = restaurant_detail.restaurant_id;

  return result;
end;
$$;

create or replace function public.restaurant_listings(restaurant_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  max_units int := (public.setting('max_units_per_listing') #>> '{}')::int;
  rows jsonb;
begin
  select coalesce(jsonb_agg(item order by item->>'name'), '[]'::jsonb)
  into rows
  from (
    select jsonb_build_object(
      'id', listings.id,
      'name', listings.name,
      'category_id', listings.category_id,
      'category', categories.name,
      'tags', coalesce(
        (
          select jsonb_agg(
            jsonb_build_object('id', dietary_tags.id, 'name', dietary_tags.name)
            order by dietary_tags.sort
          )
          from public.listing_tags
          join public.dietary_tags on dietary_tags.id = listing_tags.tag_id
          where listing_tags.listing_id = listings.id
        ),
        '[]'::jsonb
      ),
      'original_price', listings.original_price,
      'discounted_price', listings.discounted_price,
      'available', listings.quantity - listings.quantity_reserved,
      'photo_url', listings.photo_path
    ) as item
    from public.listings
    join public.categories on categories.id = listings.category_id
    where listings.restaurant_id = restaurant_listings.restaurant_id
      and public.listing_is_visible(listings)
  ) as visible;

  return jsonb_build_object(
    'max_units_per_listing', max_units,
    'listings', rows
  );
end;
$$;

comment on function public.restaurant_detail(uuid) is
  'Restaurant info, today''s opening hours and pickup window, and lat/lng. logo_url is the restaurant-logos path.';

comment on function public.restaurant_listings(uuid) is
  'Visible listings for one restaurant, plus max_units_per_listing from app_settings. photo_url is the listing-photos path.';

revoke all on function public.restaurant_detail(uuid) from public;
revoke all on function public.restaurant_listings(uuid) from public;
grant execute on function public.restaurant_detail(uuid) to anon, authenticated;
grant execute on function public.restaurant_listings(uuid) to anon, authenticated;
