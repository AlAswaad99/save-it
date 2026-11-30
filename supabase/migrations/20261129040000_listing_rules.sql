-- T05.4. The listing form reads the minimum discount from app_settings (SR-01).

create or replace function public.listing_rules()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if public.my_restaurant_id() is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  return jsonb_build_object(
    'min_discount', public.setting('min_discount'),
    'date', public.app_today()
  );
end;
$$;

comment on function public.listing_rules() is
  'Minimum discount and today''s date for the listing form.';

revoke all on function public.listing_rules() from public, anon;
grant execute on function public.listing_rules() to authenticated;
