-- T10.2. Order search by code, name, email, and phone.

begin;
select plan(17);

select ok(
  not has_function_privilege(
    'anon',
    'public.admin_search_orders(text, date, date, uuid, text, integer)',
    'execute'
  ),
  'anon cannot search orders'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.order_search_match(public.orders, public.profiles, text, text, text)',
    'execute'
  ),
  'the order search helper is not an API'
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
    'f10d0000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'sara.orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10d0000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'huda.orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10d0000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'olive.orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10d0000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'saffron.orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10d0000-0000-0000-0000-000000000005',
    'authenticated', 'authenticated', 'admin.orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set full_name = 'Sara Ahmed', phone = '+971501112233'
where id = 'f10d0000-0000-0000-0000-000000000001';
update public.profiles
set full_name = 'Huda Nasser', phone = '+971509990000'
where id = 'f10d0000-0000-0000-0000-000000000002';
update public.profiles
set role = 'restaurant'
where id in (
  'f10d0000-0000-0000-0000-000000000003',
  'f10d0000-0000-0000-0000-000000000004'
);
update public.profiles
set role = 'admin'
where id = 'f10d0000-0000-0000-0000-000000000005';

insert into public.restaurants (id, user_id, name, login_email, area_id)
values
  (
    'f10d0000-0000-0000-0000-0000000000b1',
    'f10d0000-0000-0000-0000-000000000003',
    'Olive Grove Bakery',
    'olive.orders@example.com',
    1
  ),
  (
    'f10d0000-0000-0000-0000-0000000000b2',
    'f10d0000-0000-0000-0000-000000000004',
    'Saffron Table',
    'saffron.orders@example.com',
    2
  );

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f10d0000-0000-0000-0000-0000000000a1',
    'f10d0000-0000-0000-0000-0000000000b1',
    date '2026-10-29',
    '2026-10-29 16:00:00+04',
    '2026-10-29 21:30:00+04'
  ),
  (
    'f10d0000-0000-0000-0000-0000000000a2',
    'f10d0000-0000-0000-0000-0000000000b2',
    date '2026-10-29',
    '2026-10-29 16:00:00+04',
    '2026-10-29 21:30:00+04'
  );

select set_config('app.fake_now', '2026-10-29 06:00:00+00', true);

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price, quantity
)
values
  (
    'f10d0000-0000-0000-0000-0000000000c1',
    'f10d0000-0000-0000-0000-0000000000b1',
    date '2026-10-29',
    'Croissant box',
    6, 30.00, 15.00, 4
  ),
  (
    'f10d0000-0000-0000-0000-0000000000c2',
    'f10d0000-0000-0000-0000-0000000000b1',
    date '2026-10-29',
    'Salad',
    1, 24.00, 12.00, 4
  ),
  (
    'f10d0000-0000-0000-0000-0000000000c3',
    'f10d0000-0000-0000-0000-0000000000b2',
    date '2026-10-29',
    'Soup',
    2, 20.00, 10.00, 4
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, reserved_at
)
values
  (
    'f10d0000-0000-0000-0000-0000000000e1',
    'K7Q2MX',
    'f10d0000-0000-0000-0000-000000000001',
    'Sara',
    'f10d0000-0000-0000-0000-0000000000b1',
    'f10d0000-0000-0000-0000-0000000000a1',
    'reserved', 30.00, 0.4000, 12.00,
    '2026-10-29 15:12:00+04'
  ),
  (
    'f10d0000-0000-0000-0000-0000000000e2',
    'P2C8NV',
    'f10d0000-0000-0000-0000-000000000002',
    'Huda',
    'f10d0000-0000-0000-0000-0000000000b2',
    'f10d0000-0000-0000-0000-0000000000a2',
    'collected', 23.00, 0.4000, 9.20,
    '2026-10-28 16:04:00+04'
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values
  ('f10d0000-0000-0000-0000-0000000000e1', 'f10d0000-0000-0000-0000-0000000000c1', 'Croissant box', 15.00, 30.00, 2, 30.00),
  ('f10d0000-0000-0000-0000-0000000000e1', 'f10d0000-0000-0000-0000-0000000000c2', 'Salad', 12.00, 24.00, 1, 12.00),
  ('f10d0000-0000-0000-0000-0000000000e2', 'f10d0000-0000-0000-0000-0000000000c3', 'Soup', 10.00, 20.00, 1, 10.00);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10d0000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_orders(null, null, null, null, null, 1)$$,
  'P0001',
  'SI001',
  'a customer cannot search orders'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10d0000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_orders(null, null, null, null, null, 1)$$,
  'P0001',
  'SI001',
  'a restaurant cannot search orders'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10d0000-0000-0000-0000-000000000005',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_orders(null, null, null, null, 'nope', 1)$$,
  'P0001',
  'SI001',
  'an unknown status is rejected'
);
select throws_ok(
  $$select public.admin_search_orders(null, '2026-10-30', '2026-10-01', null, null, 1)$$,
  'P0001',
  'SI001',
  'a reversed date range is rejected'
);

select is(
  (public.admin_search_orders('k7q2mx', null, null, null, null, 1) -> 'rows' -> 0 ->> 'code'),
  'K7Q2MX',
  'search by code finds the order'
);
select is(
  (public.admin_search_orders('k7q2mx', null, null, null, null, 1) -> 'rows' -> 0 ->> 'item_count')::integer,
  3,
  'item count is the sum of the quantities'
);
select is(
  (public.admin_search_orders('Ahmed', null, null, null, null, 1) -> 'rows' -> 0 ->> 'id'),
  'f10d0000-0000-0000-0000-0000000000e1',
  'search by customer name finds Sara'
);
select is(
  (public.admin_search_orders('huda.orders@example.com', null, null, null, null, 1) -> 'rows' -> 0 ->> 'code'),
  'P2C8NV',
  'search by email finds Huda'
);
select is(
  (public.admin_search_orders('50 111 2233', null, null, null, null, 1) -> 'rows' -> 0 ->> 'code'),
  'K7Q2MX',
  'search by phone ignores spaces'
);
select is(
  (
    public.admin_search_orders(
      null, null, null, 'f10d0000-0000-0000-0000-0000000000b1', null, 1
    ) ->> 'total'
  )::integer,
  1,
  'the restaurant filter keeps one restaurant'
);
select is(
  (public.admin_search_orders(null, null, null, null, 'collected', 1) -> 'rows' -> 0 ->> 'code'),
  'P2C8NV',
  'the status filter keeps collected orders'
);
select is(
  (
    public.admin_search_orders(null, '2026-10-29', '2026-10-29', null, null, 1) ->> 'total'
  )::integer,
  1,
  'the date filter uses the Dubai day of reserved_at'
);
select is(
  (public.admin_search_orders('%', null, null, null, null, 1) ->> 'total')::integer,
  0,
  'a percent sign is not a wildcard'
);
select is(
  (public.admin_search_orders(null, null, null, null, null, 1) ->> 'page_size')::integer,
  25,
  'the page holds 25 orders'
);
select ok(
  exists (
    select 1 from public.audit_log
    where action = 'search_orders'
      and actor_id = 'f10d0000-0000-0000-0000-000000000005'
  ),
  'a search is written to the audit log'
);

select * from finish();
rollback;
