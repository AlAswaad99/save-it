begin;
select plan(5);

select ok(
  not has_function_privilege('anon', 'public.pickup_window_context()', 'execute'),
  'anon cannot read the pickup context'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0520000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-ctx@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0520000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values (
  'f0520000-0000-0000-0000-0000000000b1',
  'f0520000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-ctx@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0520000-0000-0000-0000-0000000000b1', 1, '07:00', '22:00', false);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0520000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);

select is(
  public.pickup_window_context() ->> 'opens',
  '07:00',
  'the context reports today''s opening time'
);
select is(
  public.pickup_window_context() ->> 'earliest',
  '16:00',
  'the earliest pickup time comes from app_settings'
);
select is(
  public.pickup_window_context() ->> 'latest',
  '23:30',
  'the latest pickup time comes from app_settings'
);

select public.set_pickup_window('20:00', '21:30');
select is(
  public.pickup_window_context() ->> 'starts_at',
  '20:00',
  'the current window is reported in Dubai time'
);

select * from finish();
rollback;
