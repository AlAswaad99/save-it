-- T11.1 / BR-21. Keep the range on collected_at indexable across Dubai month boundaries.
create index orders_collected_month on public.orders (restaurant_id, collected_at, code)
  where status = 'collected';

create function public.payout_summary(month date, restaurant_id uuid default null)
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  target uuid;
  restaurant_name text;
  first_day date;
  result jsonb;
begin
  if public.is_admin() then
    target := restaurant_id;
  elsif public.app_role() = 'restaurant' and exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'restaurant' and p.is_active
  ) then
    target := public.my_restaurant_id();
    if restaurant_id is not null and restaurant_id is distinct from target then
      raise exception 'SI001';
    end if;
  else
    raise exception 'SI001';
  end if;

  select r.name into restaurant_name from public.restaurants r where r.id = target;
  if not found or month is null or not isfinite(month) then
    raise exception 'SI001';
  end if;
  first_day := date_trunc('month', month::timestamp)::date;

  with totals as (
    select count(*) as orders,
      coalesce(sum(o.total), 0.00) as sales,
      round(coalesce(sum(o.total * o.commission_rate), 0), 2) as commission,
      coalesce(jsonb_agg(jsonb_build_object(
        'code', btrim(o.code),
        'collected_at', to_char(o.collected_at at time zone 'Asia/Dubai', 'YYYY-MM-DD HH24:MI:SS'),
        'total', o.total::text
      ) order by o.collected_at, o.code), '[]'::jsonb) as rows
    from public.orders o
    where o.restaurant_id = target and o.status = 'collected'
      and o.collected_at >= first_day::timestamp at time zone 'Asia/Dubai'
      and o.collected_at < (first_day + interval '1 month') at time zone 'Asia/Dubai'
  )
  select jsonb_build_object(
    'restaurant_id', target, 'restaurant', restaurant_name,
    'month', to_char(first_day, 'YYYY-MM'), 'orders', orders,
    'sales', sales::text, 'commission', commission::text,
    'due', (sales - commission)::text, 'rows', rows
  ) into result from totals;
  return result;
end;
$$;

revoke all on function public.payout_summary(date, uuid) from public, anon;
grant execute on function public.payout_summary(date, uuid) to authenticated;
