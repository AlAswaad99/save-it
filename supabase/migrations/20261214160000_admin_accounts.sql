-- T09.1. Admin account functions (AD-01, NF-05).
-- The edge functions create and ban auth users. These functions change the profile and the audit log.

-- Copy the profile role into the JWT claim app_role() and the admin site both read.
update auth.users as account
set raw_app_meta_data =
  coalesce(account.raw_app_meta_data, '{}'::jsonb)
  || jsonb_build_object('role', profile.role, 'user_role', profile.role)
from public.profiles as profile
where profile.id = account.id
  and profile.role in ('admin', 'restaurant');

create or replace function public.admin_register_admin(
  target_id uuid,
  full_name text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  account_email text;
  account_role text;
  clean_name text;
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if target_id = auth.uid() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  clean_name := nullif(btrim(full_name), '');
  if clean_name is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select users.email, users.raw_app_meta_data ->> 'role'
  into account_email, account_role
  from auth.users as users
  where users.id = target_id;

  if account_email is null or account_role is distinct from 'admin' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  update public.profiles
  set
    role = 'admin',
    full_name = clean_name,
    email = account_email,
    is_active = true
  where profiles.id = target_id;

  if not found then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  insert into public.audit_log (actor_id, action, target_type, target_id, detail)
  values (
    auth.uid(),
    'create_admin',
    'admin',
    target_id,
    jsonb_build_object('email', account_email)
  );
end;
$$;

revoke all on function public.admin_register_admin(uuid, text) from public, anon;
grant execute on function public.admin_register_admin(uuid, text) to authenticated;

create or replace function public.admin_deactivate_admin(target_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if target_id = auth.uid() then
    raise exception using errcode = 'P0001', message = 'SI070';
  end if;

  if not exists (
    select 1
    from public.profiles
    where profiles.id = target_id
      and profiles.role = 'admin'
  ) then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  update public.profiles
  set is_active = false
  where profiles.id = target_id;

  insert into public.audit_log (actor_id, action, target_type, target_id)
  values (auth.uid(), 'deactivate_admin', 'admin', target_id);
end;
$$;

revoke all on function public.admin_deactivate_admin(uuid) from public, anon;
grant execute on function public.admin_deactivate_admin(uuid) to authenticated;

create or replace function public.admin_note_password_reset(target_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if target_id = auth.uid() then
    raise exception using errcode = 'P0001', message = 'SI070';
  end if;

  if not exists (
    select 1
    from public.profiles
    where profiles.id = target_id
      and profiles.role = 'admin'
      and profiles.is_active
  ) then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  insert into public.audit_log (actor_id, action, target_type, target_id)
  values (auth.uid(), 'reset_admin_password', 'admin', target_id);
end;
$$;

revoke all on function public.admin_note_password_reset(uuid) from public, anon;
grant execute on function public.admin_note_password_reset(uuid) to authenticated;
