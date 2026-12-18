create index orders_export_cursor_idx on public.orders(reserved_at,id);

-- T10.3. CSV rows for orders in a Dubai date range. Commission is not a column (AD-05).

create or replace function public.admin_export_orders_page(
  date_from date,
  date_to date,
  restaurant_id uuid, after_time timestamptz, after_id uuid, export_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  found_rows jsonb;
  audit_id uuid := export_id;
  filters jsonb := jsonb_build_object('date_from',date_from,'date_to',date_to,'restaurant_id',restaurant_id);
  cutoff timestamptz;
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if admin_export_orders_page.date_from is null
    or admin_export_orders_page.date_to is null
    or admin_export_orders_page.date_from > admin_export_orders_page.date_to
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if export_id is null then
    insert into public.audit_log(actor_id,action,target_type,detail)
    values(auth.uid(),'export_orders','order',filters)
    returning id,created_at into audit_id,cutoff;
  else
    select created_at into cutoff from public.audit_log
      where id = export_id and actor_id = auth.uid()
        and action = 'export_orders' and detail = filters;
    if not found then
      raise exception using errcode = 'P0001', message = 'SI001';
    end if;
  end if;

  with page as materialized (
    select o.* from public.orders o
    where o.reserved_at >= (date_from::timestamp at time zone 'Asia/Dubai')
      and o.reserved_at < ((date_to + 1)::timestamp at time zone 'Asia/Dubai')
      and o.reserved_at <= cutoff
      and (admin_export_orders_page.restaurant_id is null
        or o.restaurant_id = admin_export_orders_page.restaurant_id)
      and (after_time is null or (o.reserved_at,o.id) > (after_time,after_id))
    order by o.reserved_at,o.id
    limit 250
  )
  select coalesce(jsonb_agg(found.row order by found.reserved_at, found.id), '[]'::jsonb)
  into found_rows
  from (
    select
      orders.reserved_at,
      orders.id,
      jsonb_build_object(
        'cursor_time', orders.reserved_at,
        'cursor_id', orders.id,
        'code', btrim(orders.code::text),
        'date', to_char((orders.reserved_at at time zone 'Asia/Dubai')::date, 'YYYY-MM-DD'),
        'restaurant', restaurants.name,
        'items', coalesce(lines.names,''),
        'quantities', coalesce(lines.quantities,''),
        'total', trim(to_char(orders.total, '9999990.00')),
        'status', orders.status
      ) as row
    from page orders
    join public.restaurants on restaurants.id = orders.restaurant_id
    cross join lateral (
      select string_agg(i.name, '; ' order by i.name,i.listing_id) as names,
        string_agg(i.quantity::text, '; ' order by i.name,i.listing_id) as quantities
      from public.order_items i where i.order_id = orders.id
    ) lines
  ) as found;

  return jsonb_build_object('export_id',audit_id,'rows',found_rows);
end;
$$;

comment on function public.admin_export_orders_page(date, date, uuid, timestamptz, uuid, uuid) is
  'Rows for the orders CSV. One row per order. Items and quantities stay in the same name order. No commission column.';

revoke all on function public.admin_export_orders_page(date, date, uuid, timestamptz, uuid, uuid) from public, anon;
grant execute on function public.admin_export_orders_page(date, date, uuid, timestamptz, uuid, uuid) to authenticated;
