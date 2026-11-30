-- T05.6. Listing price, stock, and today's date (SR-01, BM-05).
-- Publish and remove go through RPCs. Existing orders keep their items.

create or replace function public.validate_listing()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  min_discount numeric;
begin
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

create trigger listings_validate
  before insert or update on public.listings
  for each row
  execute function public.validate_listing();

create or replace function public._require_restaurant()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  restaurant uuid;
begin
  if auth.uid() is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public.my_restaurant_id();
  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if exists (
    select 1
    from public.restaurants
    where restaurants.id = restaurant
      and restaurants.status = 'suspended'
  ) then
    raise exception using
      errcode = 'P0001',
      message = 'SI013',
      detail = jsonb_build_object(
        'support_email', public.setting('support_email') #>> '{}'
      )::text;
  end if;

  return restaurant;
end;
$$;

revoke all on function public._require_restaurant() from public, anon, authenticated;

create or replace function public.publish_listings(listing_ids uuid[])
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  restaurant uuid;
  updated_count int;
begin
  if auth.uid() is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public._require_restaurant();

  if not exists (
    select 1
    from public.pickup_windows
    where pickup_windows.restaurant_id = restaurant
      and pickup_windows.date = public.app_today()
  ) then
    raise exception using errcode = 'P0001', message = 'window_not_set';
  end if;

  if exists (
    select 1
    from unnest(listing_ids) as requested (id)
    where not exists (
      select 1
      from public.listings
      where listings.id = requested.id
        and listings.restaurant_id = restaurant
        and listings.date = public.app_today()
        and listings.status in ('draft', 'live')
    )
  ) then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  update public.listings
  set status = 'live'
  where listings.id = any (listing_ids)
    and listings.restaurant_id = restaurant
    and listings.status = 'draft';

  get diagnostics updated_count = row_count;
  return updated_count;
end;
$$;

create or replace function public.remove_listing(listing_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  restaurant uuid;
  removed_id uuid;
begin
  if auth.uid() is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public._require_restaurant();

  update public.listings
  set status = 'removed'
  where listings.id = listing_id
    and listings.restaurant_id = restaurant
    and listings.date = public.app_today()
    and listings.status <> 'removed'
  returning listings.id into removed_id;

  if removed_id is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;
end;
$$;

comment on function public.publish_listings(uuid[]) is
  'Sets today''s drafts live. Requires today''s pickup window. SI013 while suspended.';
comment on function public.remove_listing(uuid) is
  'Hides a listing. Orders and their items stay.';

revoke all on function public.publish_listings(uuid[]) from public, anon;
grant execute on function public.publish_listings(uuid[]) to authenticated;
revoke all on function public.remove_listing(uuid) from public, anon;
grant execute on function public.remove_listing(uuid) to authenticated;
