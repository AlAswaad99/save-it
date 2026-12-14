-- T08.4. Reason required, stock returns only while the window is open, BR-20.

begin;
select plan(32);

select ok(
  not has_function_privilege(
    'anon',
    'public.cancel_order(uuid, text, text)',
    'execute'
  ),
  'anon cannot cancel an order'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.cancel_order(uuid, text, text)',
    'execute'
  ),
  'a signed-in user can call cancel_order'
);
select ok(
  not has_function_privilege(
    'anon',
    'public.admin_set_restaurant_status(uuid, public.restaurant_status)',
    'execute'
  ),
  'anon cannot set a restaurant status'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.admin_set_restaurant_status(uuid, public.restaurant_status)',
    'execute'
  ),
  'a signed-in user can call admin_set_restaurant_status'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.restaurant_cancel_count(uuid)',
    'execute'
  ),
  'the cancellation count stays internal'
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
    'f0840000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-cancel@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0840000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'olive-cancel@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0840000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'other-cancel@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0840000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'admin-cancel@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f0840000-0000-0000-0000-000000000002',
  'f0840000-0000-0000-0000-000000000003'
);
update public.profiles
set role = 'admin'
where id = 'f0840000-0000-0000-0000-000000000004';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, location
)
values
  (
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-000000000002',
    'Olive Grove Bakery',
    'olive-cancel@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
  ),
  (
    'f0840000-0000-0000-0000-0000000000b2',
    'f0840000-0000-0000-0000-000000000003',
    'Other Kitchen',
    'other-cancel@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.38, 24.46), 4326)::extensions.geography
  );

select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f0840000-0000-0000-0000-0000000000a1',
    'f0840000-0000-0000-0000-0000000000b1',
    date '2026-11-23',
    '2026-11-23 12:00:00+00',
    '2026-11-23 17:30:00+00'
  ),
  (
    'f0840000-0000-0000-0000-0000000000a2',
    'f0840000-0000-0000-0000-0000000000b2',
    date '2026-11-23',
    '2026-11-23 12:00:00+00',
    '2026-11-23 19:00:00+00'
  );

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
)
values
  (
    'f0840000-0000-0000-0000-0000000000c1',
    'f0840000-0000-0000-0000-0000000000b1',
    date '2026-11-23',
    'Croissant box', 6, 40, 15, 20, 7, 'live'
  ),
  (
    'f0840000-0000-0000-0000-0000000000c2',
    'f0840000-0000-0000-0000-0000000000b2',
    date '2026-11-23',
    'Soup', 6, 40, 15, 4, 1, 'live'
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount,
  cancel_reason, cancelled_at, expired_at, collected_at
)
values
  (
    'f0840000-0000-0000-0000-0000000000e1', 'ERR234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e2', 'PCK234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e3', 'END234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e4', 'THR234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e5', 'FR2345',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e6', 'FVE234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e7', 'SXT234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'reserved', 15, 0.4000, 6, null, null, null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e8', 'PST234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'cancelled', 15, 0.4000, 6, 'sold_out',
    '2026-10-14 13:00:00+00', null, null
  ),
  (
    'f0840000-0000-0000-0000-0000000000e9', 'EXP234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'expired', 15, 0.4000, 6, null, null,
    '2026-11-23 13:00:00+00', null
  ),
  (
    'f0840000-0000-0000-0000-0000000000ea', 'DNE234',
    'f0840000-0000-0000-0000-000000000001', 'Sara',
    'f0840000-0000-0000-0000-0000000000b1',
    'f0840000-0000-0000-0000-0000000000a1',
    'collected', 15, 0.4000, 6, null, null, null,
    '2026-11-23 13:00:00+00'
  ),
  (
    'f0840000-0000-0000-0000-0000000000eb', 'PTH234',
    'f0840000-0000-0000-0000-000000000001', 'Lina',
    'f0840000-0000-0000-0000-0000000000b2',
    'f0840000-0000-0000-0000-0000000000a2',
    'reserved', 15, 0.4000, 6, null, null, null, null
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
select
  orders.id,
  case
    when orders.restaurant_id = 'f0840000-0000-0000-0000-0000000000b2'::uuid
      then 'f0840000-0000-0000-0000-0000000000c2'::uuid
    else 'f0840000-0000-0000-0000-0000000000c1'::uuid
  end,
  'Croissant box', 15, 40, 1, 15
from public.orders
where orders.id in (
  'f0840000-0000-0000-0000-0000000000e1',
  'f0840000-0000-0000-0000-0000000000e2',
  'f0840000-0000-0000-0000-0000000000e3',
  'f0840000-0000-0000-0000-0000000000e4',
  'f0840000-0000-0000-0000-0000000000e5',
  'f0840000-0000-0000-0000-0000000000e6',
  'f0840000-0000-0000-0000-0000000000e7',
  'f0840000-0000-0000-0000-0000000000eb'
);

update public.restaurants
set status = 'suspended'
where id = 'f0840000-0000-0000-0000-0000000000b2';

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000e2', 'sold_out', null)$$,
  'P0001',
  'SI001',
  'a customer cannot cancel an order'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000e1', null, null)$$,
  'P0001',
  'SI040',
  'a cancel needs a reason'
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000e1', 'other', '  ')$$,
  'P0001',
  'SI040',
  'other needs a note'
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000e1', 'customer_request', null)$$,
  'P0001',
  'SI040',
  'a restaurant cannot use the admin reason'
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000eb', 'sold_out', null)$$,
  'P0001',
  'SI001',
  'a restaurant cannot cancel another kitchen'
);
select throws_ok(
  $$select public.cancel_order('f0840000-0000-0000-0000-0000000000ea', 'sold_out', null)$$,
  'P0001',
  'SI041',
  'a collected order cannot be cancelled'
);
select throws_ok(
  $$select public.admin_set_restaurant_status(
    'f0840000-0000-0000-0000-0000000000b1', 'active')$$,
  'P0001',
  'SI001',
  'a restaurant cannot lift its own pause'
);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$update public.listings
    set name = 'Renamed'
    where id = 'f0840000-0000-0000-0000-0000000000c2'$$,
  'P0001',
  'SI013',
  'a paused restaurant still cannot edit a listing'
);
select is(
  (public.cancel_order(
    'f0840000-0000-0000-0000-0000000000eb', 'closing_early', null
  ) ->> 'stock_returned')::boolean,
  true,
  'a paused restaurant can still cancel and stock comes back'
);
select is(
  (select quantity_reserved from public.listings
    where id = 'f0840000-0000-0000-0000-0000000000c2'),
  0,
  'the paused cancel returned the reserved portion'
);
select is(
  (select status::text from public.restaurants
    where id = 'f0840000-0000-0000-0000-0000000000b2'),
  'suspended',
  'one cancel does not lift a pause'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  (public.cancel_order(
    'f0840000-0000-0000-0000-0000000000e2', 'sold_out', null
  ) ->> 'stock_returned')::boolean,
  true,
  'stock returns while the window is open'
);
select is(
  (select quantity_reserved from public.listings
    where id = 'f0840000-0000-0000-0000-0000000000c1'),
  6,
  'the open cancel frees one reserved item'
);
select is(
  (
    select payload ->> 'route'
    from public.outbox
    where template = 'order_cancelled'
      and payload ->> 'order_id' = 'f0840000-0000-0000-0000-0000000000e2'
  ),
  '/orders/f0840000-0000-0000-0000-0000000000e2',
  'the cancel push opens the customer order'
);
select is(
  (
    select payload ->> 'restaurant'
    from public.outbox
    where template = 'order_cancellation'
      and payload ->> 'order_id' = 'f0840000-0000-0000-0000-0000000000e2'
  ),
  'Olive Grove Bakery',
  'the cancel email names the restaurant'
);

select set_config('app.fake_now', '2026-11-23 18:00:00+00', true);
select is(
  (public.cancel_order(
    'f0840000-0000-0000-0000-0000000000e3', 'closing_early', null
  ) ->> 'stock_returned')::boolean,
  false,
  'stock stays reserved once the window has ended'
);
select is(
  (select quantity_reserved from public.listings
    where id = 'f0840000-0000-0000-0000-0000000000c1'),
  6,
  'a late cancel does not change quantity_reserved'
);
select is(
  (public.today_summary() ->> 'cancellation_warning')::boolean,
  false,
  'two cancels stay under the warning'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000004',
    'role', 'authenticated'
  )::text,
  true
);
select public.cancel_order(
  'f0840000-0000-0000-0000-0000000000e4', 'customer_request', null
);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  (select status::text from public.restaurants
    where id = 'f0840000-0000-0000-0000-0000000000b1'),
  'active',
  'the third cancel, including an admin cancel, leaves the restaurant active'
);
select is(
  (public.today_summary() ->> 'cancellation_warning')::boolean,
  true,
  'the third cancel turns on the Today warning'
);

select public.cancel_order('f0840000-0000-0000-0000-0000000000e5', 'sold_out', null);
select is(
  (public.today_summary() ->> 'cancellation_warning')::boolean,
  true,
  'the fourth cancel still warns and does not pause'
);

select public.cancel_order('f0840000-0000-0000-0000-0000000000e6', 'sold_out', null);
select is(
  (select status::text from public.restaurants
    where id = 'f0840000-0000-0000-0000-0000000000b1'),
  'suspended',
  'the fifth cancel pauses the restaurant'
);
select is(
  (public.today_summary() ->> 'cancellation_warning')::boolean,
  false,
  'a paused restaurant does not also show the warning'
);

select set_config('app.fake_now', '2026-11-23 18:10:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000004',
    'role', 'authenticated'
  )::text,
  true
);
select public.admin_set_restaurant_status(
  'f0840000-0000-0000-0000-0000000000b1', 'active'
);
select is(
  (
    select cancellation_lifted_at
    from public.restaurants
    where id = 'f0840000-0000-0000-0000-0000000000b1'
  ),
  '2026-11-23 18:10:00+00'::timestamptz,
  'lifting the pause stamps cancellation_lifted_at'
);
select is(
  (select count(*) from public.audit_log
    where action = 'set_restaurant_status'
      and target_id = 'f0840000-0000-0000-0000-0000000000b1'),
  1::bigint,
  'the lift is written to the audit log'
);

select set_config('app.fake_now', '2026-11-23 18:20:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0840000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select public.cancel_order('f0840000-0000-0000-0000-0000000000e7', 'other', 'Short of stock');
select is(
  (select status::text from public.restaurants
    where id = 'f0840000-0000-0000-0000-0000000000b1'),
  'active',
  'a cancel after the lift does not pause them again'
);
select is(
  (public.today_summary() ->> 'cancellation_warning')::boolean,
  false,
  'cancels from before the lift do not count toward the warning'
);

select * from finish();
rollback;
