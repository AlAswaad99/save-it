-- T08.3. Today's orders for the signed-in restaurant (BM-08).

create or replace function public.restaurant_orders(
  status public.order_status default null
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  restaurant uuid;
  wanted public.order_status := status;
  result jsonb;
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public.my_restaurant_id();
  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select coalesce(
    jsonb_agg(payload order by reserved_at desc, order_id desc),
    '[]'::jsonb
  )
  into result
  from (
    select
      orders.reserved_at,
      orders.id as order_id,
      jsonb_build_object(
        'id', orders.id,
        'code', btrim(orders.code::text),
        'status', orders.status,
        'customer_name', orders.customer_name,
        'reserved_at', orders.reserved_at,
        'window_start', windows.starts_at,
        'window_end', windows.ends_at,
        'total', orders.total,
        'cancel_reason', orders.cancel_reason,
        'cancel_note', orders.cancel_note,
        'items', coalesce(
          (
            select jsonb_agg(
              jsonb_build_object(
                'name', items.name,
                'quantity', items.quantity,
                'line_total', items.line_total
              )
              order by items.name
            )
            from public.order_items as items
            where items.order_id = orders.id
          ),
          '[]'::jsonb
        )
      ) as payload
    from public.orders
    join public.pickup_windows as windows
      on windows.id = orders.pickup_window_id
    where orders.restaurant_id = restaurant
      and windows.date = public.app_today()
      and (wanted is null or orders.status = wanted)
  ) rows;

  return result;
end;
$$;

comment on function public.restaurant_orders(public.order_status) is
  'Today''s orders for the signed-in restaurant, newest reserved_at first. A null status returns every status.';

revoke all on function public.restaurant_orders(public.order_status) from public, anon;
grant execute on function public.restaurant_orders(public.order_status) to authenticated;
