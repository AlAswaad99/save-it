-- T10.1. Customer search, and a lift that restarts the no-show count.

begin;
select plan(20);

select ok(
  not has_function_privilege(
    'anon',
    'public.admin_search_customers(text, text, integer)',
    'execute'
  ),
  'anon cannot search customers'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.customer_noshow_count(uuid, timestamptz, integer)',
    'execute'
  ),
  'the no-show count helper is not an API'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.customer_search_match(text, text, text, text, text, text)',
    'execute'
  ),
  'the search match helper is not an API'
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
    'f10b0000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'sara.customers@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10b0000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'huda.customers@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10b0000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'olive.customers@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f10b0000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'admin.customers@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
select
  '00000000-0000-0000-0000-000000000000',
  ('f10c0000-0000-0000-0000-' || lpad(n::text, 12, '0'))::uuid,
  'authenticated',
  'authenticated',
  'filler-customer-' || n || '@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{}'::jsonb,
  now(),
  now(),
  '', '', '', '', ''
from generate_series(1, 26) as n;

update public.profiles
set full_name = 'Sara Ahmed', phone = '+971501112233'
where id = 'f10b0000-0000-0000-0000-000000000001';
update public.profiles
set full_name = 'Huda Nasser', phone = '+971509876543', status = 'suspended'
where id = 'f10b0000-0000-0000-0000-000000000002';
update public.profiles
set role = 'restaurant', full_name = 'Olive Manager'
where id = 'f10b0000-0000-0000-0000-000000000003';
update public.profiles
set role = 'admin', full_name = 'Aisha Rahman'
where id = 'f10b0000-0000-0000-0000-000000000004';
update public.profiles
set full_name = 'Filler Customer'
where email like 'filler-customer-%@example.com';

insert into public.restaurants (id, user_id, name, login_email, area_id)
values (
  'f10b0000-0000-0000-0000-0000000000b1',
  'f10b0000-0000-0000-0000-000000000003',
  'Olive Grove Bakery',
  'olive.customers@example.com',
  1
);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values (
  'f10b0000-0000-0000-0000-0000000000a1',
  'f10b0000-0000-0000-0000-0000000000b1',
  date '2026-12-16',
  '2026-12-16 12:00:00+04',
  '2026-12-16 21:00:00+04'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, expired_at
)
values
  (
    'f10b0000-0000-0000-0000-0000000000e1',
    'SARA2A',
    'f10b0000-0000-0000-0000-000000000001',
    'Sara',
    'f10b0000-0000-0000-0000-0000000000b1',
    'f10b0000-0000-0000-0000-0000000000a1',
    'expired', 20.00, 0.4000, 8.00,
    '2026-12-14 08:00:00+00'
  ),
  (
    'f10b0000-0000-0000-0000-0000000000e2',
    'SARA2B',
    'f10b0000-0000-0000-0000-000000000001',
    'Sara',
    'f10b0000-0000-0000-0000-0000000000b1',
    'f10b0000-0000-0000-0000-0000000000a1',
    'expired', 15.00, 0.4000, 6.00,
    '2026-12-10 08:00:00+00'
  ),
  (
    'f10b0000-0000-0000-0000-0000000000e3',
    'SARA2C',
    'f10b0000-0000-0000-0000-000000000001',
    'Sara',
    'f10b0000-0000-0000-0000-0000000000b1',
    'f10b0000-0000-0000-0000-0000000000a1',
    'expired', 12.00, 0.4000, 4.80,
    '2026-10-01 08:00:00+00'
  );

select set_config('app.fake_now', '2026-12-16 08:00:00+00', true);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10b0000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_customers(null, null, 1)$$,
  'P0001',
  'SI001',
  'a customer cannot search customers'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10b0000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_customers(null, null, 1)$$,
  'P0001',
  'SI001',
  'a restaurant cannot search customers'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f10b0000-0000-0000-0000-000000000004',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_search_customers(null, 'banned', 1)$$,
  'P0001',
  'SI001',
  'an unknown status is rejected'
);

select is(
  (public.admin_search_customers('Sara', null, 1) ->> 'total')::integer,
  1,
  'search by name finds Sara'
);
select is(
  (public.admin_search_customers('Sara', null, 1) -> 'rows' -> 0 ->> 'noshow_count')::integer,
  2,
  'no-shows outside the suspend period are left out'
);
select is(
  (public.admin_search_customers('Sara', null, 1) -> 'rows' -> 0 ->> 'order_count')::integer,
  3,
  'order count includes every order'
);
select is(
  (public.admin_search_customers('huda.customers@example.com', null, 1) -> 'rows' -> 0 ->> 'status'),
  'suspended',
  'search by email finds Huda'
);
select is(
  (public.admin_search_customers('50 111 2233', null, 1) -> 'rows' -> 0 ->> 'id'),
  'f10b0000-0000-0000-0000-000000000001',
  'search by phone ignores spaces'
);
select is(
  (
    select count(*)
    from jsonb_array_elements(public.admin_search_customers(null, 'suspended', 1) -> 'rows') as row
    where row ->> 'id' = 'f10b0000-0000-0000-0000-000000000001'
  )::integer,
  0,
  'the status filter leaves Sara out while she is active'
);
select is(
  (public.admin_search_customers('%', null, 1) ->> 'total')::integer,
  0,
  'a percent sign is not a wildcard'
);
select is(
  (public.admin_search_customers(null, null, 1) ->> 'total')::integer,
  28,
  'the list counts every customer'
);
select is(
  jsonb_array_length(public.admin_search_customers(null, null, 2) -> 'rows'),
  3,
  'page 2 holds the rows past the first 25'
);
select is(
  (public.admin_search_customers('olive.customers@example.com', null, 1) ->> 'total')::integer,
  0,
  'a restaurant login is not a customer'
);

select public.admin_set_customer_status(
  'f10b0000-0000-0000-0000-000000000001',
  'suspend'
);
select public.admin_set_customer_status(
  'f10b0000-0000-0000-0000-000000000001',
  'lift'
);
select is(
  (public.admin_search_customers('Sara', null, 1) -> 'rows' -> 0 ->> 'noshow_count')::integer,
  0,
  'a lift drops no-shows from before that moment'
);

select set_config('app.fake_now', '2026-12-16 09:00:00+00', true);
insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, expired_at
)
values (
  'f10b0000-0000-0000-0000-0000000000e4',
  'SARA2D',
  'f10b0000-0000-0000-0000-000000000001',
  'Sara',
  'f10b0000-0000-0000-0000-0000000000b1',
  'f10b0000-0000-0000-0000-0000000000a1',
  'expired', 18.00, 0.4000, 7.20,
  '2026-12-16 09:00:00+00'
);
select is(
  (public.admin_search_customers('Sara', null, 1) -> 'rows' -> 0 ->> 'noshow_count')::integer,
  1,
  'a no-show after the lift counts again'
);
select is(
  public.refresh_customer_status('f10b0000-0000-0000-0000-000000000001')::text,
  'active',
  'one no-show after the lift does not suspend them'
);
select ok(
  exists (
    select 1 from public.audit_log
    where action = 'search_customers'
      and actor_id = 'f10b0000-0000-0000-0000-000000000004'
  ),
  'a search is written to the audit log'
);

select * from finish();
rollback;
