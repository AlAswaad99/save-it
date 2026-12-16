-- T10.1. Admin customer search. No-shows are expired orders after suspension_lifted_at,
-- inside noshow_suspend_period_days from app_settings. A lift restarts that count.

create or replace function public.admin_search_customers(
  q text,
  status text,
  page integer
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  page_size constant integer := 25;
  clean_status text;
  clean_page integer;
  term text;
  pattern text;
  digits text;
  period_days integer;
  total_count integer;
  found_rows jsonb;
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  clean_status := nullif(lower(btrim(coalesce(admin_search_customers.status, ''))), '');
  if clean_status is null or clean_status = 'all' then
    clean_status := null;
  elsif clean_status not in ('active', 'warned', 'suspended') then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  clean_page := greatest(coalesce(admin_search_customers.page, 1), 1);
  term := btrim(coalesce(admin_search_customers.q, ''));
  pattern := '%' || replace(replace(replace(term, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  digits := regexp_replace(term, '\D', '', 'g');
  period_days := (public.setting('noshow_suspend_period_days') #>> '{}')::integer;

  if period_days is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select count(*)::integer
  into total_count
  from public.profiles
  where profiles.role = 'customer'
    and (clean_status is null or profiles.status::text = clean_status)
    and public.customer_search_match(profiles.full_name, profiles.email, profiles.phone, term, pattern, digits);

  select coalesce(jsonb_agg(found.row order by found.sort_name, found.email), '[]'::jsonb)
  into found_rows
  from (
    select
      lower(coalesce(profiles.full_name, profiles.email, '')) as sort_name,
      profiles.email,
      jsonb_build_object(
        'id', profiles.id,
        'full_name', profiles.full_name,
        'email', profiles.email,
        'phone', profiles.phone,
        'status', profiles.status,
        'order_count', (
          select count(*)::integer
          from public.orders
          where orders.customer_id = profiles.id
        ),
        'noshow_count', public.customer_noshow_count(profiles.id, profiles.suspension_lifted_at, period_days)
      ) as row
    from public.profiles
    where profiles.role = 'customer'
      and (clean_status is null or profiles.status::text = clean_status)
      and public.customer_search_match(profiles.full_name, profiles.email, profiles.phone, term, pattern, digits)
    order by lower(coalesce(profiles.full_name, profiles.email, '')), profiles.email
    limit page_size
    offset (clean_page - 1) * page_size
  ) as found;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'search_customers',
    'profile',
    null,
    jsonb_build_object(
      'q', term,
      'status', coalesce(clean_status, 'all'),
      'page', clean_page
    )
  );

  return jsonb_build_object(
    'page', clean_page,
    'page_size', page_size,
    'total', total_count,
    'rows', found_rows
  );
end;
$$;

comment on function public.admin_search_customers(text, text, integer) is
  'Admin customer list. noshow_count ignores expiries at or before suspension_lifted_at.';

revoke all on function public.admin_search_customers(text, text, integer) from public, anon;
grant execute on function public.admin_search_customers(text, text, integer) to authenticated;

-- Helpers stay private. Search owns the only grant.
create or replace function public.customer_search_match(
  full_name text,
  email text,
  phone text,
  term text,
  pattern text,
  digits text
)
returns boolean
language sql
immutable
as $$
  select term = ''
    or coalesce(full_name, '') ilike pattern escape '\'
    or coalesce(email, '') ilike pattern escape '\'
    or coalesce(phone, '') ilike pattern escape '\'
    or (
      digits <> ''
      and regexp_replace(coalesce(phone, ''), '\D', '', 'g') like '%' || digits || '%'
    );
$$;

create or replace function public.customer_noshow_count(
  customer uuid,
  lifted timestamptz,
  period_days integer
)
returns integer
language sql
stable
set search_path = public
as $$
  select count(*)::integer
  from public.orders
  where orders.customer_id = customer_noshow_count.customer
    and orders.status = 'expired'
    and orders.expired_at is not null
    and orders.expired_at > coalesce(customer_noshow_count.lifted, '-infinity'::timestamptz)
    and orders.expired_at >= public.app_now() - make_interval(days => customer_noshow_count.period_days);
$$;

revoke all on function public.customer_search_match(text, text, text, text, text, text) from public, anon, authenticated;
revoke all on function public.customer_noshow_count(uuid, timestamptz, integer) from public, anon, authenticated;
