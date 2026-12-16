-- T10.3. CSV rows for orders in a Dubai date range. Commission is not a column (AD-05).

create or replace function public.admin_export_orders(
  date_from date,
  date_to date,
  restaurant_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  found_rows jsonb;
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if admin_export_orders.date_from is null
    or admin_export_orders.date_to is null
    or admin_export_orders.date_from > admin_export_orders.date_to
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select coalesce(jsonb_agg(found.row order by found.reserved_at, found.code), '[]'::jsonb)
  into found_rows
  from (
    select
      orders.reserved_at,
      orders.code,
      jsonb_build_object(
        'code', btrim(orders.code::text),
        'date', to_char((orders.reserved_at at time zone 'Asia/Dubai')::date, 'YYYY-MM-DD'),
        'restaurant', restaurants.name,
        'items', coalesce((
          select string_agg(order_items.name, '; ' order by order_items.name)
          from public.order_items
          where order_items.order_id = orders.id
        ), ''),
        'quantities', coalesce((
          select string_agg(order_items.quantity::text, '; ' order by order_items.name)
          from public.order_items
          where order_items.order_id = orders.id
        ), ''),
        'total', trim(to_char(orders.total, '9999990.00')),
        'status', orders.status
      ) as row
    from public.orders
    join public.restaurants
      on restaurants.id = orders.restaurant_id
    where (orders.reserved_at at time zone 'Asia/Dubai')::date
        between admin_export_orders.date_from and admin_export_orders.date_to
      and (
        admin_export_orders.restaurant_id is null
        or orders.restaurant_id = admin_export_orders.restaurant_id
      )
  ) as found;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'export_orders',
    'order',
    null,
    jsonb_build_object(
      'date_from', admin_export_orders.date_from,
      'date_to', admin_export_orders.date_to,
      'restaurant_id', admin_export_orders.restaurant_id
    )
  );

  return found_rows;
end;
$$;

comment on function public.admin_export_orders(date, date, uuid) is
  'Rows for the orders CSV. One row per order. Items and quantities stay in the same name order. No commission column.';

revoke all on function public.admin_export_orders(date, date, uuid) from public, anon;
grant execute on function public.admin_export_orders(date, date, uuid) to authenticated;
