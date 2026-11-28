-- T05.8. Repeat yesterday: yesterday's live listings become today's drafts (BM-04).

create or replace function public.copy_yesterday_listings()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  restaurant uuid;
  yesterday date;
begin
  if auth.uid() is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public._require_restaurant();
  yesterday := public.app_today() - 1;

  insert into public.listings (
    restaurant_id,
    date,
    name,
    category_id,
    original_price,
    discounted_price,
    quantity,
    quantity_reserved,
    photo_path,
    status,
    copied_from_id
  )
  select
    restaurant,
    public.app_today(),
    source.name,
    source.category_id,
    source.original_price,
    source.discounted_price,
    source.quantity,
    0,
    source.photo_path,
    'draft',
    source.id
  from public.listings as source
  where source.restaurant_id = restaurant
    and source.date = yesterday
    and source.status = 'live'
    and not exists (
      select 1
      from public.listings as existing
      where existing.restaurant_id = restaurant
        and existing.date = public.app_today()
        and existing.copied_from_id = source.id
    );

  insert into public.listing_tags (listing_id, tag_id)
  select copies.id, source_tags.tag_id
  from public.listings as copies
  join public.listing_tags as source_tags
    on source_tags.listing_id = copies.copied_from_id
  where copies.restaurant_id = restaurant
    and copies.date = public.app_today()
    and copies.status = 'draft'
    and copies.copied_from_id is not null
    and not exists (
      select 1
      from public.listing_tags as already
      where already.listing_id = copies.id
        and already.tag_id = source_tags.tag_id
    );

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
          listings.photo_path,
          listings.copied_from_id,
          listings.created_at
        from public.listings
        where listings.restaurant_id = restaurant
          and listings.date = public.app_today()
          and listings.status = 'draft'
          and listings.copied_from_id is not null
      ) as items
    ),
    '[]'::jsonb
  );
end;
$$;

comment on function public.copy_yesterday_listings() is
  'Copies yesterday''s live listings into today as drafts. A second call does not duplicate.';

revoke all on function public.copy_yesterday_listings() from public, anon;
grant execute on function public.copy_yesterday_listings() to authenticated;
