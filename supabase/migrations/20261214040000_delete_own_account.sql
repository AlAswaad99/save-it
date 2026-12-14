-- T08.6. A customer can delete their account unless a reserved order is still open.
-- Orders stay for reports, with the name replaced before the login is removed.

create or replace function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  blocked uuid;
begin
  if caller is null or public.app_role() is distinct from 'customer' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select orders.id
  into blocked
  from public.orders
  where orders.customer_id = caller
    and orders.status = 'reserved'
  order by orders.reserved_at desc, orders.id desc
  limit 1;

  if blocked is not null then
    raise exception using
      errcode = 'P0001',
      message = 'SI060',
      detail = jsonb_build_object('order_id', blocked)::text;
  end if;

  update public.orders
  set
    customer_name = 'Deleted customer',
    customer_id = null
  where orders.customer_id = caller;

  delete from auth.users
  where id = caller;
end;
$$;

revoke all on function public.delete_own_account() from public, anon;
grant execute on function public.delete_own_account() to authenticated;
