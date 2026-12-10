-- T07.8. my_status reports the caller's status and recent no-shows (CA-17, SR-04).

create or replace function public.my_status()
returns jsonb
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  caller_role public.user_role;
  caller_status public.customer_status;
  lifted timestamptz;
  warn_at int;
  suspend_at int;
  period_days int;
  noshows int;
begin
  if caller is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select profiles.role, profiles.status, profiles.suspension_lifted_at
  into caller_role, caller_status, lifted
  from public.profiles
  where profiles.id = caller;

  if caller_role is distinct from 'customer' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  warn_at := (public.setting('noshow_warn_count') #>> '{}')::int;
  suspend_at := (public.setting('noshow_suspend_count') #>> '{}')::int;
  period_days := (public.setting('noshow_suspend_period_days') #>> '{}')::int;

  select count(*)
  into noshows
  from public.orders
  where orders.customer_id = caller
    and orders.status = 'expired'
    and orders.expired_at is not null
    and orders.expired_at > coalesce(lifted, '-infinity'::timestamptz)
    and orders.expired_at >= public.app_now() - make_interval(days => period_days);

  return jsonb_build_object(
    'status', caller_status,
    'noshow_count', noshows,
    'warn_at', warn_at,
    'suspend_at', suspend_at
  );
end;
$$;

comment on function public.my_status() is
  'Customer status and recent no-shows. warn_at and suspend_at are the counts from app_settings.';

revoke all on function public.my_status() from public, anon;
grant execute on function public.my_status() to authenticated;
