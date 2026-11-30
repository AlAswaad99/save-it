begin;
select plan(29);

select ok(
  not has_function_privilege(
    'anon',
    'public.set_pickup_window(time, time)',
    'execute'
  ),
  'anon cannot set a pickup window'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.set_pickup_window(time, time)',
    'execute'
  ),
  'a signed-in user can call set_pickup_window'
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
    'f0500000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-w5@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0500000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'kitchen-w5@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0500000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'admin-w5@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0500000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'norow-w5@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f0500000-0000-0000-0000-000000000002',
  'f0500000-0000-0000-0000-000000000004'
);
update public.profiles
set role = 'admin'
where id = 'f0500000-0000-0000-0000-000000000003';

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values (
  'f0500000-0000-0000-0000-0000000000b1',
  'f0500000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-w5@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

-- Monday 10:00–22:00. Saturday 18:00–02:00. Sunday closed.
insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values
  ('f0500000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false),
  ('f0500000-0000-0000-0000-0000000000b1', 6, '18:00', '02:00', false),
  ('f0500000-0000-0000-0000-0000000000b1', 0, null, null, true);

select throws_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'P0001',
  'SI001',
  'a caller with no session is rejected'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0500000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'P0001',
  'SI001',
  'a customer cannot set a pickup window'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0500000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'P0001',
  'SI001',
  'an admin cannot set a pickup window'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0500000-0000-0000-0000-000000000004',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'P0001',
  'SI001',
  'a restaurant login without a restaurant row is rejected'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0500000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

-- Monday 14:00 in Dubai. The window has not started.
select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);

select throws_ok(
  $$select public.set_pickup_window('21:00', '16:00')$$,
  'P0001',
  'SI011',
  'a window that leaves today is rejected'
);

select throws_ok(
  $$select public.set_pickup_window('15:00', '18:00')$$,
  'P0001',
  'SI010',
  'a start before the earliest pickup time is rejected'
);
select throws_ok(
  $$select public.set_pickup_window('16:00', '23:45')$$,
  'P0001',
  'SI010',
  'an end after the latest pickup time is rejected'
);
select throws_ok(
  $$select public.set_pickup_window('16:00', '22:30')$$,
  'P0001',
  'SI010',
  'an end after closing is rejected'
);

do $$
declare
  detail text;
begin
  begin
    perform public.set_pickup_window('09:00'::time, '18:00'::time);
  exception
    when sqlstate 'P0001' then
      get stacked diagnostics detail = pg_exception_detail;
  end;
  perform set_config('test.si010', coalesce(detail, ''), true);
end $$;

select is(
  current_setting('test.si010', true)::jsonb ->> 'earliest',
  '16:00',
  'SI010 reports the earliest pickup time from settings'
);
select is(
  current_setting('test.si010', true)::jsonb ->> 'opens',
  '10:00',
  'SI010 reports today''s opening time'
);
select is(
  current_setting('test.si010', true)::jsonb ->> 'latest',
  '23:30',
  'SI010 reports the latest pickup time from settings'
);
select is(
  current_setting('test.si010', true)::jsonb ->> 'closes',
  '22:00',
  'SI010 reports today''s closing time'
);

select lives_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'a window inside both ranges is saved'
);
select is(
  (
    select starts_at
    from public.pickup_windows
    where restaurant_id = 'f0500000-0000-0000-0000-0000000000b1'
  ),
  '2026-11-23 12:00:00+00'::timestamptz,
  '16:00 Dubai is stored as UTC'
);
select is(
  (select count(*) from public.pickup_windows),
  1::bigint,
  'the first save creates one window'
);

select lives_ok(
  $$select public.set_pickup_window('17:00', '21:30')$$,
  'the same day can be edited before any orders'
);
select is(
  (select count(*) from public.pickup_windows),
  1::bigint,
  'editing keeps a single window for the day'
);
select is(
  (
    select ends_at
    from public.pickup_windows
    where restaurant_id = 'f0500000-0000-0000-0000-0000000000b1'
  ),
  '2026-11-23 17:30:00+00'::timestamptz,
  'the edited end is 21:30 Dubai'
);

insert into public.orders (
  code, customer_id, customer_name, restaurant_id, pickup_window_id,
  total, commission_rate, commission_amount
)
values (
  'ABC234',
  'f0500000-0000-0000-0000-000000000001',
  'Ada',
  'f0500000-0000-0000-0000-0000000000b1',
  (select id from public.pickup_windows),
  15.00,
  0.4000,
  6.00
);

select throws_ok(
  $$select public.set_pickup_window('17:00', '21:00')$$,
  'P0001',
  'SI012',
  'an end time cannot move earlier once an order exists'
);

select lives_ok(
  $$select public.set_pickup_window('16:30', '22:00')$$,
  'before the window starts, the start can change and the end can move later'
);
select is(
  (
    select starts_at
    from public.pickup_windows
    where restaurant_id = 'f0500000-0000-0000-0000-0000000000b1'
      and date = date '2026-11-23'
  ),
  '2026-11-23 12:30:00+00'::timestamptz,
  'the start moved to 16:30 Dubai before the window opened'
);

select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);
select throws_ok(
  $$select public.set_pickup_window('17:00', '22:00')$$,
  'P0001',
  'SI012',
  'the start cannot change after the window has started when orders exist'
);
select lives_ok(
  $$select public.set_pickup_window('16:30', '22:00')$$,
  'the same start is allowed after the window has started'
);

delete from public.orders;
select lives_ok(
  $$select public.set_pickup_window('18:00', '20:00')$$,
  'with no orders the window can shrink after it has started'
);

select set_config('app.fake_now', '2026-11-22 12:00:00+00', true);
select throws_ok(
  $$select public.set_pickup_window('16:00', '21:00')$$,
  'P0001',
  'SI010',
  'a closed day cannot take a window'
);

select set_config('app.fake_now', '2026-11-21 14:00:00+00', true);
select throws_ok(
  $$select public.set_pickup_window('17:00', '21:00')$$,
  'P0001',
  'SI010',
  'an overnight service rejects a start before opening'
);
select lives_ok(
  $$select public.set_pickup_window('18:00', '23:30')$$,
  'an overnight service accepts a same-day window up to the latest pickup time'
);

select * from finish();
rollback;
