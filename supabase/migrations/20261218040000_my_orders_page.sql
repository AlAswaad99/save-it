create index orders_customer_history_idx on public.orders(customer_id, reserved_at desc, id desc);

-- T07.6. my_orders returns the signed-in customer's active or past orders (CA-14).

create or replace function public.my_orders_page(scope text, before_time timestamptz, before_id uuid, target_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  caller_role public.user_role;
  result jsonb;
begin
  if caller is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select profiles.role
  into caller_role
  from public.profiles
  where profiles.id = caller;

  if caller_role is distinct from 'customer' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if scope is distinct from 'active' and scope is distinct from 'past' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select coalesce(jsonb_agg(payload order by reserved_at desc, order_id desc), '[]'::jsonb)
  into result
  from (
    select
      orders.reserved_at, orders.id as order_id,
      jsonb_build_object(
        'id', orders.id,
        'server_now', public.app_now(),
        'code', btrim(orders.code::text),
        'status', orders.status,
        'restaurant_name', restaurants.name,
        'address', restaurants.address,
        'lat', case
          when restaurants.location is null then null
          else extensions.st_y(restaurants.location::extensions.geometry)
        end,
        'lng', case
          when restaurants.location is null then null
          else extensions.st_x(restaurants.location::extensions.geometry)
        end,
        'window_start', windows.starts_at,
        'window_end', windows.ends_at,
        'total', orders.total,
        'cancel_reason', orders.cancel_reason,
        'cancel_note', orders.cancel_note,
        'reserved_at', orders.reserved_at,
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
    join public.restaurants on restaurants.id = orders.restaurant_id
    join public.pickup_windows as windows on windows.id = orders.pickup_window_id
    where orders.customer_id = caller
      and (target_id is null or orders.id = target_id)
      and (before_time is null or (orders.reserved_at,orders.id) < (before_time,before_id))
      and (
        (scope = 'active' and orders.status = 'reserved')
        or (
          scope = 'past'
          and orders.status in ('collected', 'cancelled', 'expired')
        )
      )
    order by orders.reserved_at desc, orders.id desc
    limit case when scope = 'past' then 25 else null end
  ) rows;

  return result;
end;
$$;

comment on function public.my_orders_page(text,timestamptz,uuid,uuid) is
  'Active or past orders for the signed-in customer, newest first.';

revoke all on function public.my_orders_page(text,timestamptz,uuid,uuid) from public, anon;
grant execute on function public.my_orders_page(text,timestamptz,uuid,uuid) to authenticated;
