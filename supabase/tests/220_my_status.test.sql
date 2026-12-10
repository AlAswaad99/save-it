-- T07.8. my_status is customer-only and counts recent no-shows.
begin;
select plan(8);

create function pg_temp.status_error()
returns text
language plpgsql
as $$
declare
  msg text;
begin
  begin
    perform public.my_status();
    msg := 'ok';
  exception
    when others then
      get stacked diagnostics msg = message_text;
  end;
  return msg;
end;
$$;

select ok(
  not has_function_privilege('anon', 'public.my_status()', 'execute'),
  'anon cannot read customer status'
);
select ok(
  not has_function_privilege('public', 'public.my_status()', 'execute'),
  'public cannot read customer status'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values
  (
    '00000000-0000-0000-0000-000000000000',
    'f0740000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'warned-status@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0740000-0000-0000-0000-000000000010',
    'authenticated', 'authenticated', 'kitchen-status@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0740000-0000-0000-0000-000000000010';

update public.profiles
set
  full_name = 'Warned Wynn',
  phone = '+971501740001',
  terms_accepted_at = timestamptz '2026-11-01 08:00:00+00',
  status = 'warned',
  suspension_lifted_at = timestamptz '2026-11-01 00:00:00+00'
where id = 'f0740000-0000-0000-0000-000000000001';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, address
)
values (
  'f0740000-0000-0000-0000-0000000000b1',
  'f0740000-0000-0000-0000-000000000010',
  'Olive Grove Bakery',
  'kitchen-status@example.com',
  1,
  'Shams Boutik'
);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0740000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values (
  'f0740000-0000-0000-0000-0000000000e1',
  'f0740000-0000-0000-0000-0000000000b1',
  '2026-11-23',
  timestamptz '2026-11-23 16:00:00+04',
  timestamptz '2026-11-23 21:00:00+04'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, reserved_at, expired_at
)
values
  (
    'f0740000-0000-0000-0000-0000000000a1',
    'K7Q2MX',
    'f0740000-0000-0000-0000-000000000001',
    'Wynn',
    'f0740000-0000-0000-0000-0000000000b1',
    'f0740000-0000-0000-0000-0000000000e1',
    'expired', 15, 0.40, 6,
    timestamptz '2026-11-20 12:00:00+00',
    timestamptz '2026-11-20 17:00:00+00'
  ),
  (
    'f0740000-0000-0000-0000-0000000000a2',
    'M4NP2Q',
    'f0740000-0000-0000-0000-000000000001',
    'Wynn',
    'f0740000-0000-0000-0000-0000000000b1',
    'f0740000-0000-0000-0000-0000000000e1',
    'expired', 15, 0.40, 6,
    timestamptz '2026-11-21 12:00:00+00',
    timestamptz '2026-11-21 17:00:00+00'
  ),
  (
    'f0740000-0000-0000-0000-0000000000a3',
    'H3K8WR',
    'f0740000-0000-0000-0000-000000000001',
    'Wynn',
    'f0740000-0000-0000-0000-0000000000b1',
    'f0740000-0000-0000-0000-0000000000e1',
    'expired', 15, 0.40, 6,
    timestamptz '2026-10-01 12:00:00+00',
    timestamptz '2026-10-01 17:00:00+00'
  );

select set_config('request.jwt.claims', '{}', true);
select is(pg_temp.status_error(), 'SI001', 'a caller with no session is rejected');

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0740000-0000-0000-0000-000000000010',
    'role', 'authenticated'
  )::text,
  true
);
select is(pg_temp.status_error(), 'SI001', 'a restaurant login cannot read customer status');

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0740000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select is(public.my_status()->>'status', 'warned', 'the profile status is returned');
select is((public.my_status()->>'noshow_count')::int, 2, 'only recent no-shows count');
select is((public.my_status()->>'warn_at')::int, 2, 'warn_at comes from app_settings');
select is((public.my_status()->>'suspend_at')::int, 3, 'suspend_at comes from app_settings');

select * from finish();
rollback;
