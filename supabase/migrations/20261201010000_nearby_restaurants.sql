-- T06.1. Nearby restaurants for Explore (CA-06, CA-07, NF-03).
-- Guests and customers both call this. A missing session is a guest, not SI001.

create or replace function public.nearby_restaurants(
  lat double precision,
  lng double precision,
  radius_m double precision default null,
  category_id smallint default null,
  tag_ids smallint[] default null,
  q text default null
)
returns table (
  id uuid,
  name text,
  logo_url text,
  distance_m double precision,
  window_start timestamptz,
  window_end timestamptz,
  min_price numeric,
  items_left integer
)
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  origin extensions.geography;
  radius double precision;
  nuts smallint;
  wanted smallint[];
  hide_nuts boolean;
  needle text;
  -- The argument shares its name with listings.category_id.
  filter_category smallint := category_id;
  today date;
  now_ts timestamptz;
  local_ts timestamp;
  today_dow int;
  yesterday_dow int;
  local_time time;
begin
  if lat is null or lng is null then
    return;
  end if;

  radius := coalesce(
    radius_m,
    (public.setting('search_radius_m') #>> '{}')::double precision
  );
  if radius is null or radius < 0 then
    return;
  end if;

  origin := extensions.st_setsrid(
    extensions.st_makepoint(lng, lat),
    4326
  )::extensions.geography;

  select dietary_tags.id
  into nuts
  from public.dietary_tags
  where dietary_tags.name = 'Contains nuts';

  hide_nuts := nuts is not null and nuts = any(coalesce(tag_ids, '{}'::smallint[]));
  select coalesce(array_agg(distinct picked), '{}'::smallint[])
  into wanted
  from unnest(coalesce(tag_ids, '{}'::smallint[])) as picked
  where picked is distinct from nuts;

  needle := nullif(btrim(q), '');
  today := public.app_today();
  now_ts := public.app_now();
  local_ts := now_ts at time zone 'Asia/Dubai';
  today_dow := extract(dow from local_ts)::int;
  yesterday_dow := (today_dow + 6) % 7;
  local_time := local_ts::time;

  return query
  select
    restaurants.id,
    restaurants.name,
    restaurants.logo_path as logo_url,
    extensions.st_distance(restaurants.location, origin) as distance_m,
    windows.starts_at as window_start,
    windows.ends_at as window_end,
    matched.min_price,
    matched.items_left
  from public.restaurants
  join lateral (
    select
      min(listings.discounted_price) as min_price,
      sum(listings.quantity - listings.quantity_reserved)::integer as items_left
    from public.listings
    where listings.restaurant_id = restaurants.id
      and listings.status = 'live'
      and listings.date = today
      and listings.quantity > listings.quantity_reserved
      and (filter_category is null or listings.category_id = filter_category)
      and (
        cardinality(wanted) = 0
        or exists (
          select 1
          from public.listing_tags
          where listing_tags.listing_id = listings.id
            and listing_tags.tag_id = any(wanted)
        )
      )
      and (
        not hide_nuts
        or not exists (
          select 1
          from public.listing_tags
          where listing_tags.listing_id = listings.id
            and listing_tags.tag_id = nuts
        )
      )
  ) as matched on matched.items_left is not null
  join public.pickup_windows as windows
    on windows.restaurant_id = restaurants.id
    and windows.date = today
    and windows.ends_at > now_ts
  left join public.opening_hours as today_hours
    on today_hours.restaurant_id = restaurants.id
    and today_hours.weekday = today_dow
  left join public.opening_hours as yesterday_hours
    on yesterday_hours.restaurant_id = restaurants.id
    and yesterday_hours.weekday = yesterday_dow
  where restaurants.location is not null
    and restaurants.status = 'active'
    and extensions.st_dwithin(restaurants.location, origin, radius)
    and (
      needle is null
      or strpos(lower(restaurants.name), lower(needle)) > 0
    )
    and (
      (
        today_hours.restaurant_id is not null
        and not today_hours.is_closed
        and (
          (
            today_hours.closes_at > today_hours.opens_at
            and local_time >= today_hours.opens_at
            and local_time < today_hours.closes_at
          )
          or (
            today_hours.closes_at < today_hours.opens_at
            and local_time >= today_hours.opens_at
          )
        )
      )
      or (
        yesterday_hours.restaurant_id is not null
        and not yesterday_hours.is_closed
        and yesterday_hours.closes_at < yesterday_hours.opens_at
        and local_time < yesterday_hours.closes_at
      )
    )
  order by extensions.st_distance(restaurants.location, origin), restaurants.name;
end;
$$;

comment on function public.nearby_restaurants(
  double precision,
  double precision,
  double precision,
  smallint,
  smallint[],
  text
) is
  'Active restaurants, open now, with a visible listing, nearest first. '
  'radius_m defaults to search_radius_m. category_id keeps listings in that category. '
  'tag_ids matches any listed tag except Contains nuts: that id hides nut items (No nuts). '
  'q is a case-insensitive restaurant name. logo_url is the restaurant-logos object path. '
  'min_price and items_left count only the listings that match the filters.';

revoke all on function public.nearby_restaurants(
  double precision,
  double precision,
  double precision,
  smallint,
  smallint[],
  text
) from public;
grant execute on function public.nearby_restaurants(
  double precision,
  double precision,
  double precision,
  smallint,
  smallint[],
  text
) to anon, authenticated;
