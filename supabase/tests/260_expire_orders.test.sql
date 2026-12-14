-- T08.5. Expiry does not return stock. No-shows warn, then suspend, until an admin lifts it.

begin;
select plan(23);

select ok(
  not has_function_privilege('anon', 'public.expire_orders()', 'execute'),
  'anon cannot expire orders'
);
select ok(
  not has_function_privilege('authenticated', 'public.expire_orders()', 'execute'),
  'a signed-in user cannot expire orders'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.refresh_customer_status(uuid)',
    'execute'
  ),
  'a signed-in user cannot refresh a customer'
);
select ok(
  exists (
    select 1 from cron.job
    where jobname = 'expire_orders'
      and schedule = '*/5 * * * *'
  ),
  'expire_orders is scheduled every five minutes'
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
    'f0850000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-expire@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0850000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'olive-expire@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0850000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'admin-expire@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0850000-0000-0000-0000-000000000002';
update public.profiles
set role = 'admin'
where id = 'f0850000-0000-0000-0000-000000000003';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, location
)
values (
  'f0850000-0000-0000-0000-0000000000b1',
  'f0850000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'olive-expire@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

select set_config('app.fake_now', '2026-11-20 10:00:00+00', true);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f0850000-0000-0000-0000-0000000000a1',
    'f0850000-0000-0000-0000-0000000000b1',
    date '2026-11-20',
    '2026-11-20 12:00:00+00',
    '2026-11-20 17:00:00+00'
  ),
  (
    'f0850000-0000-0000-0000-0000000000a2',
    'f0850000-0000-0000-0000-0000000000b1',
    date '2026-11-21',
    '2026-11-21 12:00:00+00',
    '2026-11-21 17:00:00+00'
  ),
  (
    'f0850000-0000-0000-0000-0000000000a3',
    'f0850000-0000-0000-0000-0000000000b1',
    date '2026-11-29',
    '2026-11-29 12:00:00+00',
    '2026-11-29 16:00:00+00'
  ),
  (
    'f0850000-0000-0000-0000-0000000000a4',
    'f0850000-0000-0000-0000-0000000000b1',
    date '2027-01-15',
    '2027-01-15 12:00:00+00',
    '2027-01-15 16:00:00+00'
  ),
  (
    'f0850000-0000-0000-0000-0000000000a5',
    'f0850000-0000-0000-0000-0000000000b1',
    date '2027-02-01',
    '2027-02-01 12:00:00+00',
    '2027-02-01 17:00:00+00'
  );

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
)
values (
  'f0850000-0000-0000-0000-0000000000c1',
  'f0850000-0000-0000-0000-0000000000b1',
  date '2026-11-20',
  'Croissant box', 6, 40, 15, 4, 2, 'live'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount
)
values
  (
    'f0850000-0000-0000-0000-0000000000e1', 'EXPA23',
    'f0850000-0000-0000-0000-000000000001', 'Sara',
    'f0850000-0000-0000-0000-0000000000b1',
    'f0850000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6
  ),
  (
    'f0850000-0000-0000-0000-0000000000e2', 'EXPB23',
    'f0850000-0000-0000-0000-000000000001', 'Sara',
    'f0850000-0000-0000-0000-0000000000b1',
    'f0850000-0000-0000-0000-0000000000a2',
    'reserved', 15, 0.4000, 6
  ),
  (
    'f0850000-0000-0000-0000-0000000000e3', 'EXPC23',
    'f0850000-0000-0000-0000-000000000001', 'Sara',
    'f0850000-0000-0000-0000-0000000000b1',
    'f0850000-0000-0000-0000-0000000000a3',
    'reserved', 15, 0.4000, 6
  ),
  (
    'f0850000-0000-0000-0000-0000000000e4', 'EXPD23',
    'f0850000-0000-0000-0000-000000000001', 'Sara',
    'f0850000-0000-0000-0000-0000000000b1',
    'f0850000-0000-0000-0000-0000000000a4',
    'reserved', 15, 0.4000, 6
  ),
  (
    'f0850000-0000-0000-0000-0000000000e5', 'HELD23',
    'f0850000-0000-0000-0000-000000000001', 'Sara',
    'f0850000-0000-0000-0000-0000000000b1',
    'f0850000-0000-0000-0000-0000000000a5',
    'reserved', 15, 0.4000, 6
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values
  (
    'f0850000-0000-0000-0000-0000000000e1',
    'f0850000-0000-0000-0000-0000000000c1',
    'Croissant box', 15, 40, 1, 15
  ),
  (
    'f0850000-0000-0000-0000-0000000000e2',
    'f0850000-0000-0000-0000-0000000000c1',
    'Croissant box', 15, 40, 1, 15
  );

select set_config('app.fake_now', '2026-11-20 18:00:00+00', true);
select is(public.expire_orders(), 1, 'one ended order expires');
select is(
  (select status::text from public.orders
    where id = 'f0850000-0000-0000-0000-0000000000e5'),
  'reserved',
  'an open window stays reserved'
);
select is(
  (select quantity_reserved from public.listings
    where id = 'f0850000-0000-0000-0000-0000000000c1'),
  2,
  'expiry does not return stock'
);
select is(
  (select status::text from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'),
  'active',
  'one no-show does not warn'
);
select is(
  (
    select payload ->> 'route'
    from public.outbox
    where template = 'order_expired'
      and payload ->> 'order_id' = 'f0850000-0000-0000-0000-0000000000e1'
  ),
  '/orders/f0850000-0000-0000-0000-0000000000e1',
  'the expiry push opens the customer order'
);

select set_config('app.fake_now', '2026-11-21 18:00:00+00', true);
select is(public.expire_orders(), 1, 'the second ended order expires');
select is(
  (select status::text from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'),
  'warned',
  'two no-shows in seven days warn the customer'
);
select is(public.expire_orders(), 0, 'a second run expires nothing new');
select is(
  (select count(*) from public.outbox where template = 'order_expired'),
  2::bigint,
  'a second run does not queue the push again'
);

select set_config('app.fake_now', '2026-11-29 18:00:00+00', true);
select is(
  public.refresh_customer_status('f0850000-0000-0000-0000-000000000001')::text,
  'active',
  'the warning clears when the seven-day count drops'
);
select is(public.expire_orders(), 1, 'the third no-show expires');
select is(
  (select status::text from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'),
  'suspended',
  'three no-shows in thirty days suspend the customer'
);

select set_config('app.fake_now', '2027-01-15 18:00:00+00', true);
select is(
  public.refresh_customer_status('f0850000-0000-0000-0000-000000000001')::text,
  'suspended',
  'a suspension stays after the no-shows roll out of the window'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0850000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_set_customer_status(
    'f0850000-0000-0000-0000-000000000001', 'lift')$$,
  'P0001',
  'SI001',
  'a restaurant cannot lift a customer'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0850000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select public.admin_set_customer_status(
  'f0850000-0000-0000-0000-000000000001', 'lift'
);
select is(
  (select status::text from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'),
  'active',
  'an admin lift sets the customer active'
);
select is(
  (
    select suspension_lifted_at
    from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'
  ),
  '2027-01-15 18:00:00+00'::timestamptz,
  'the lift stamps suspension_lifted_at'
);
select is(
  (select count(*) from public.audit_log
    where action = 'set_customer_status'
      and target_id = 'f0850000-0000-0000-0000-000000000001'),
  1::bigint,
  'the lift is written to the audit log'
);

select set_config('app.fake_now', '2027-01-15 18:10:00+00', true);
select is(public.expire_orders(), 1, 'one order expires after the lift');
select is(
  (select status::text from public.profiles
    where id = 'f0850000-0000-0000-0000-000000000001'),
  'active',
  'one no-show after the lift does not suspend them again'
);

select * from finish();
rollback;
