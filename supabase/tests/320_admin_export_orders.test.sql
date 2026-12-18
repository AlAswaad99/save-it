-- T10.3. CSV export rows: agreed columns, no commission.

begin;
select plan(16);

select ok(
  not has_function_privilege(
    'anon',
    'public.admin_export_orders(date, date, uuid)',
    'execute'
  ),
  'anon cannot export orders'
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
    'f10e0000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'sara.export@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10e0000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'olive.export@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10e0000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'saffron.export@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10e0000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'admin.export@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set full_name = 'Sara Ahmed', phone = '+971501112233'
where id = 'f10e0000-0000-0000-0000-000000000001';
update public.profiles
set role = 'restaurant'
where id in (
  'f10e0000-0000-0000-0000-000000000002',
  'f10e0000-0000-0000-0000-000000000003'
);
update public.profiles
set role = 'admin'
where id = 'f10e0000-0000-0000-0000-000000000004';

insert into public.restaurants (id, user_id, name, login_email, area_id)
values
  (
    'f10e0000-0000-0000-0000-0000000000b1',
    'f10e0000-0000-0000-0000-000000000002',
    'Olive Grove Bakery',
    'olive.export@example.com',
    1
  ),
  (
    'f10e0000-0000-0000-0000-0000000000b2',
    'f10e0000-0000-0000-0000-000000000003',
    'Saffron, Table',
    'saffron.export@example.com',
    2
  );

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f10e0000-0000-0000-0000-0000000000a1',
    'f10e0000-0000-0000-0000-0000000000b1',
    date '2026-10-29',
    '2026-10-29 16:00:00+04',
    '2026-10-29 21:30:00+04'
  ),
  (
    'f10e0000-0000-0000-0000-0000000000a2',
    'f10e0000-0000-0000-0000-0000000000b2',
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
    'f10e0000-0000-0000-0000-0000000000c1',
    'f10e0000-0000-0000-0000-0000000000b1',
    date '2026-10-29', 'Croissant box', 6, 30.00, 15.00, 4
  ),
  (
    'f10e0000-0000-0000-0000-0000000000c2',
    'f10e0000-0000-0000-0000-0000000000b1',
    date '2026-10-29', 'Salad', 1, 24.00, 12.00, 4
  ),
  (
    'f10e0000-0000-0000-0000-0000000000c3',
    'f10e0000-0000-0000-0000-0000000000b2',
    date '2026-10-29', 'Soup', 2, 20.00, 10.00, 4
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, reserved_at
)
values
  (
    'f10e0000-0000-0000-0000-0000000000e1',
    'K7Q2MX',
    'f10e0000-0000-0000-0000-000000000001',
    'Sara',
    'f10e0000-0000-0000-0000-0000000000b1',
    'f10e0000-0000-0000-0000-0000000000a1',
    'reserved', 42.00, 0.4000, 16.80,
    '2026-10-29 15:12:00+04'
  ),
  (
    'f10e0000-0000-0000-0000-0000000000e2',
    'P2C8NV',
    'f10e0000-0000-0000-0000-000000000001',
    'Sara',
    'f10e0000-0000-0000-0000-0000000000b2',
    'f10e0000-0000-0000-0000-0000000000a2',
    'collected', 10.00, 0.4000, 4.00,
    '2026-10-28 16:04:00+04'
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values
  ('f10e0000-0000-0000-0000-0000000000e1', 'f10e0000-0000-0000-0000-0000000000c1', 'Croissant box', 15.00, 30.00, 2, 30.00),
  ('f10e0000-0000-0000-0000-0000000000e1', 'f10e0000-0000-0000-0000-0000000000c2', 'Salad', 12.00, 24.00, 1, 12.00),
  ('f10e0000-0000-0000-0000-0000000000e2', 'f10e0000-0000-0000-0000-0000000000c3', 'Soup', 10.00, 20.00, 1, 10.00);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10e0000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_export_orders('2026-10-01', '2026-10-29', null)$$,
  'P0001',
  'SI001',
  'a customer cannot export orders'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10e0000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_export_orders('2026-10-01', '2026-10-29', null)$$,
  'P0001',
  'SI001',
  'a restaurant cannot export orders'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10e0000-0000-0000-0000-000000000004',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_export_orders(null, '2026-10-29', null)$$,
  'P0001',
  'SI001',
  'a missing date is rejected'
);
select throws_ok(
  $$select public.admin_export_orders('2026-10-30', '2026-10-01', null)$$,
  'P0001',
  'SI001',
  'a reversed date range is rejected'
);

select is(
  jsonb_array_length(public.admin_export_orders('2026-10-28', '2026-10-29', null)),
  2,
  'the period includes every restaurant'
);
select is(
  (public.admin_export_orders('2026-10-28', '2026-10-29', null) -> 0 ->> 'code'),
  'P2C8NV',
  'rows are ordered by the Dubai day'
);
select is(
  (public.admin_export_orders('2026-10-28', '2026-10-29', null) -> 1 ->> 'items'),
  'Croissant box; Salad',
  'items stay in name order'
);
select is(
  (public.admin_export_orders('2026-10-28', '2026-10-29', null) -> 1 ->> 'quantities'),
  '2; 1',
  'quantities follow the same order as the items'
);
select is(
  (public.admin_export_orders('2026-10-28', '2026-10-29', null) -> 1 ->> 'total'),
  '42.00',
  'the total keeps two decimal places'
);
select is(
  (
    public.admin_export_orders(
      '2026-10-28',
      '2026-10-29',
      'f10e0000-0000-0000-0000-0000000000b1'
    ) -> 0 ->> 'restaurant'
  ),
  'Olive Grove Bakery',
  'one restaurant limits the file'
);
select ok(
  not ((public.admin_export_orders('2026-10-28', '2026-10-29', null) -> 0) ? 'commission'),
  'commission is not a column'
);
select ok(
  exists (
    select 1 from public.audit_log
    where action = 'export_orders'
      and actor_id = 'f10e0000-0000-0000-0000-000000000004'
  ),
  'an export is written to the audit log'
);

create temporary table first_export as
select public.admin_export_orders_page('2026-10-28','2026-10-29',null,null,null,null) as result;
select is(jsonb_array_length(result->'rows'),2,'paged export includes both rows') from first_export;
select is(result->'rows'->1->>'quantities','2; 1','aligned quantities') from first_export;
select is(jsonb_array_length(public.admin_export_orders_page('2026-10-28','2026-10-29',null,
  (result->'rows'->0->>'cursor_time')::timestamptz,(result->'rows'->0->>'cursor_id')::uuid,
  (result->>'export_id')::uuid)->'rows'),1,'next page excludes previous row') from first_export;

select * from finish();
rollback;
