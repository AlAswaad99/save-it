-- Dev testing only. Null leaves the business clock on the real time.
-- Set a date on the dev project to keep listings and reserved orders on that
-- day. The time of day still follows Asia/Dubai, so a pickup window still ends.
-- Never set this in a migration: prod must stay null.

insert into public.app_settings (key, value)
values ('dev_hold_date', 'null'::jsonb);

create or replace function public.dev_held_now()
returns timestamptz
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  held text := public.setting('dev_hold_date') #>> '{}';
begin
  if held is null or btrim(held) = '' then
    return null;
  end if;

  return (held::date + (now() at time zone 'Asia/Dubai')::time)
    at time zone 'Asia/Dubai';
end;
$$;

comment on function public.dev_held_now() is
  'The dev hold date at the real Dubai time of day, or null when the hold is off.';

revoke all on function public.dev_held_now() from public;
grant execute on function public.dev_held_now() to anon, authenticated, service_role;

create or replace function public.app_now()
returns timestamptz
language sql
stable
set search_path = public
as $$
  select coalesce(
    nullif(current_setting('app.fake_now', true), '')::timestamptz,
    public.dev_held_now(),
    now()
  );
$$;

comment on function public.app_now() is
  'now(), unless a test sets app.fake_now, or dev_hold_date keeps an earlier day.';
