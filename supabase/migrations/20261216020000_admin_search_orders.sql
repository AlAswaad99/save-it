-- T10.2. Admin order search by code, customer name, email, and phone.
-- Dates are the Asia/Dubai calendar date of reserved_at.

create or replace function public.admin_search_orders(
  q text,
  date_from date,
  date_to date,
  restaurant_id uuid,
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
  total_count integer;
  found_rows jsonb;
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  clean_status := nullif(lower(btrim(coalesce(admin_search_orders.status, ''))), '');
  if clean_status is null or clean_status = 'all' then
    clean_status := null;
  elsif clean_status not in ('reserved', 'collected', 'cancelled', 'expired') then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if admin_search_orders.date_from is not null
    and admin_search_orders.date_to is not null
    and admin_search_orders.date_from > admin_search_orders.date_to
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  clean_page := greatest(coalesce(admin_search_orders.page, 1), 1);
  term := btrim(coalesce(admin_search_orders.q, ''));
  pattern := '%' || replace(replace(replace(term, '\', '\\'), '%', '\%'), '_', '\_') || '%';
  digits := regexp_replace(term, '\D', '', 'g');

  select count(*)::integer
  into total_count
  from public.orders
  left join public.profiles
    on profiles.id = orders.customer_id
  where public.order_search_match(orders, profiles, term, pattern, digits)
    and (admin_search_orders.date_from is null
      or (orders.reserved_at at time zone 'Asia/Dubai')::date >= admin_search_orders.date_from)
    and (admin_search_orders.date_to is null
      or (orders.reserved_at at time zone 'Asia/Dubai')::date <= admin_search_orders.date_to)
    and (admin_search_orders.restaurant_id is null
      or orders.restaurant_id = admin_search_orders.restaurant_id)
    and (clean_status is null or orders.status::text = clean_status);

  select coalesce(jsonb_agg(found.row order by found.reserved_at desc, found.code), '[]'::jsonb)
  into found_rows
  from (
    select
      orders.reserved_at,
      orders.code,
      jsonb_build_object(
        'id', orders.id,
        'code', btrim(orders.code::text),
        'reserved_at', orders.reserved_at,
        'restaurant_id', orders.restaurant_id,
        'restaurant_name', restaurants.name,
        'customer_name', coalesce(profiles.full_name, orders.customer_name),
        'item_count', coalesce((
          select sum(order_items.quantity)::integer
          from public.order_items
          where order_items.order_id = orders.id
        ), 0),
        'total', orders.total,
        'commission_amount', orders.commission_amount,
        'status', orders.status
      ) as row
    from public.orders
    join public.restaurants
      on restaurants.id = orders.restaurant_id
    left join public.profiles
      on profiles.id = orders.customer_id
    where public.order_search_match(orders, profiles, term, pattern, digits)
      and (admin_search_orders.date_from is null
        or (orders.reserved_at at time zone 'Asia/Dubai')::date >= admin_search_orders.date_from)
      and (admin_search_orders.date_to is null
        or (orders.reserved_at at time zone 'Asia/Dubai')::date <= admin_search_orders.date_to)
      and (admin_search_orders.restaurant_id is null
        or orders.restaurant_id = admin_search_orders.restaurant_id)
      and (clean_status is null or orders.status::text = clean_status)
    order by orders.reserved_at desc, orders.code
    limit page_size
    offset (clean_page - 1) * page_size
  ) as found;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'search_orders',
    'order',
    null,
    jsonb_build_object(
      'q', term,
      'date_from', admin_search_orders.date_from,
      'date_to', admin_search_orders.date_to,
      'restaurant_id', admin_search_orders.restaurant_id,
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

comment on function public.admin_search_orders(text, date, date, uuid, text, integer) is
  'Admin order list. Search matches the code, the customer snapshot name, and the profile name, email, and phone.';

revoke all on function public.admin_search_orders(text, date, date, uuid, text, integer) from public, anon;
grant execute on function public.admin_search_orders(text, date, date, uuid, text, integer) to authenticated;

create or replace function public.order_search_match(
  picked public.orders,
  customer public.profiles,
  term text,
  pattern text,
  digits text
)
returns boolean
language sql
stable
as $$
  select term = ''
    or btrim((picked).code::text) ilike pattern escape '\'
    or coalesce((picked).customer_name, '') ilike pattern escape '\'
    or coalesce((customer).full_name, '') ilike pattern escape '\'
    or coalesce((customer).email, '') ilike pattern escape '\'
    or coalesce((customer).phone, '') ilike pattern escape '\'
    or (
      digits <> ''
      and regexp_replace(coalesce((customer).phone, ''), '\D', '', 'g') like '%' || digits || '%'
    );
$$;

revoke all on function public.order_search_match(public.orders, public.profiles, text, text, text)
  from public, anon, authenticated;
