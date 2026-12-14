begin;
select plan(10);

select ok(
  not has_function_privilege('anon', 'public.today_summary()', 'execute'),
  'anon cannot read the restaurant summary'
);
select ok(
  has_function_privilege('authenticated', 'public.today_summary()', 'execute'),
  'a signed-in user can call today_summary'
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
    'f0510000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-sum@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0510000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'kitchen-sum@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0510000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values (
  'f0510000-0000-0000-0000-0000000000b1',
  'f0510000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-sum@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0510000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

select throws_ok(
  $$select public.today_summary()$$,
  'P0001',
  'SI001',
  'a caller with no session is rejected'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0510000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.today_summary()$$,
  'P0001',
  'SI001',
  'a customer cannot read the restaurant summary'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0510000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);

select ok(
  (public.today_summary() -> 'window') = 'null'::jsonb,
  'a day with no window reports none'
);
select is(
  (public.today_summary() ->> 'live_listings')::int,
  0,
  'live listings start at zero'
);
select is(
  public.today_summary() ->> 'status',
  'active',
  'the summary includes the restaurant status'
);
select is(
  (public.today_summary() ->> 'date')::date,
  date '2026-11-23',
  'the summary date is today in Asia/Dubai'
);

select public.set_pickup_window('16:00', '21:00');

insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
values (
  'f0510000-0000-0000-0000-0000000000b1',
  date '2026-11-22',
  '2026-11-22 12:00:00+00',
  '2026-11-22 17:00:00+00'
);

-- A live row from yesterday has to be written while that day is "today".
select set_config('app.fake_now', '2026-11-22 10:00:00+00', true);
insert into public.listings (
  restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
)
values (
  'f0510000-0000-0000-0000-0000000000b1', date '2026-11-22',
  'Yesterday cake', 6, 30, 12, 3, 0, 'live'
);

select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);
insert into public.listings (
  restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
)
values
  (
    'f0510000-0000-0000-0000-0000000000b1', date '2026-11-23',
    'Croissant box', 6, 40, 15, 6, 2, 'live'
  ),
  (
    'f0510000-0000-0000-0000-0000000000b1', date '2026-11-23',
    'Cinnamon rolls', 6, 25, 10, 2, 2, 'live'
  ),
  (
    'f0510000-0000-0000-0000-0000000000b1', date '2026-11-23',
    'Fruit tart', 6, 35, 14, 5, 0, 'draft'
  ),
  (
    'f0510000-0000-0000-0000-0000000000b1', date '2026-11-23',
    'Old loaf', 6, 20, 8, 4, 0, 'removed'
  );

insert into public.orders (
  code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount
)
values
  (
    'ABC234', 'f0510000-0000-0000-0000-000000000001', 'Ada',
    'f0510000-0000-0000-0000-0000000000b1',
    (select id from public.pickup_windows where date = date '2026-11-23'),
    'reserved', 15, 0.4000, 6
  ),
  (
    'DEF456', 'f0510000-0000-0000-0000-000000000001', 'Ada',
    'f0510000-0000-0000-0000-0000000000b1',
    (select id from public.pickup_windows where date = date '2026-11-23'),
    'reserved', 10, 0.4000, 4
  ),
  (
    'GHK567', 'f0510000-0000-0000-0000-000000000001', 'Ada',
    'f0510000-0000-0000-0000-0000000000b1',
    (select id from public.pickup_windows where date = date '2026-11-23'),
    'collected', 12, 0.4000, 4.80
  ),
  (
    'JKL789', 'f0510000-0000-0000-0000-000000000001', 'Ada',
    'f0510000-0000-0000-0000-0000000000b1',
    (select id from public.pickup_windows where date = date '2026-11-23'),
    'cancelled', 8, 0.4000, 3.20
  ),
  (
    'MNP234', 'f0510000-0000-0000-0000-000000000001', 'Ada',
    'f0510000-0000-0000-0000-0000000000b1',
    (select id from public.pickup_windows where date = date '2026-11-22'),
    'reserved', 12, 0.4000, 4.80
  );

select is(
  public.today_summary(),
  jsonb_build_object(
    'status', 'active',
    'support_email', public.setting('support_email') #>> '{}',
    'cancellation_warning', false,
    'date', '2026-11-23',
    'window', jsonb_build_object(
      'id', (select id from public.pickup_windows where date = date '2026-11-23'),
      'starts_at', '2026-11-23 12:00:00+00'::timestamptz,
      'ends_at', '2026-11-23 17:00:00+00'::timestamptz
    ),
    'live_listings', 2,
    'items_left', 4,
    'reserved', 2,
    'collected', 1
  ),
  'counts include today''s live stock and today''s reserved and collected orders'
);

update public.restaurants
set status = 'suspended'
where id = 'f0510000-0000-0000-0000-0000000000b1';

select is(
  public.today_summary() ->> 'status',
  'suspended',
  'a paused restaurant still receives its summary'
);

select * from finish();
rollback;
