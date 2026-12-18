-- T07.6. my_orders is customer-only and splits active from past.
begin;
select plan(20);

create function pg_temp.orders_error(p_scope text)
returns text
language plpgsql
as $$
declare
  msg text;
begin
  begin
    perform public.my_orders(p_scope);
    msg := 'ok';
  exception
    when others then
      get stacked diagnostics msg = message_text;
  end;
  return msg;
end;
$$;

select ok(
  not has_function_privilege('anon', 'public.my_orders(text)', 'execute'),
  'anon cannot list orders'
);
select ok(
  not has_function_privilege('public', 'public.my_orders(text)', 'execute'),
  'public cannot list orders'
);
select ok(
  has_function_privilege('authenticated', 'public.my_orders(text)', 'execute'),
  'a signed-in user can call my_orders'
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
    'f0730000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'ada-orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0730000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'other-orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0730000-0000-0000-0000-000000000010',
    'authenticated', 'authenticated', 'kitchen-orders@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0730000-0000-0000-0000-000000000010';

update public.profiles
set
  full_name = 'Ada Lovelace',
  phone = '+971501730001',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
where id = 'f0730000-0000-0000-0000-000000000001';

update public.profiles
set
  full_name = 'Other Customer',
  phone = '+971501730002',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
where id = 'f0730000-0000-0000-0000-000000000002';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, address, location
)
values (
  'f0730000-0000-0000-0000-0000000000b1',
  'f0730000-0000-0000-0000-000000000010',
  'Olive Grove Bakery',
  'kitchen-orders@example.com',
  1,
  'Shams Boutik',
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0730000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values (
  'f0730000-0000-0000-0000-0000000000e1',
  'f0730000-0000-0000-0000-0000000000b1',
  '2026-11-23',
  timestamptz '2026-11-23 16:00:00+04',
  timestamptz '2026-11-23 21:00:00+04'
);

insert into public.listings (
  id, restaurant_id, date, name, category_id,
  original_price, discounted_price, quantity, status
)
values (
  'f0730000-0000-0000-0000-0000000000c1',
  'f0730000-0000-0000-0000-0000000000b1',
  '2026-11-23', 'Croissant box', 6, 40, 15, 6, 'live'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, reserved_at,
  cancel_reason, cancel_note
)
values
  (
    'f0730000-0000-0000-0000-0000000000a1',
    'K7Q2MX',
    'f0730000-0000-0000-0000-000000000001',
    'Ada',
    'f0730000-0000-0000-0000-0000000000b1',
    'f0730000-0000-0000-0000-0000000000e1',
    'reserved', 15, 0.40, 6,
    timestamptz '2026-11-23 12:00:00+00',
    null, null
  ),
  (
    'f0730000-0000-0000-0000-0000000000a2',
    'M4NP2Q',
    'f0730000-0000-0000-0000-000000000001',
    'Ada',
    'f0730000-0000-0000-0000-0000000000b1',
    'f0730000-0000-0000-0000-0000000000e1',
    'cancelled', 12, 0.40, 4.80,
    timestamptz '2026-11-23 11:00:00+00',
    'sold_out', null
  ),
  (
    'f0730000-0000-0000-0000-0000000000a3',
    'H3K8WR',
    'f0730000-0000-0000-0000-000000000001',
    'Ada',
    'f0730000-0000-0000-0000-0000000000b1',
    'f0730000-0000-0000-0000-0000000000e1',
    'expired', 15, 0.40, 6,
    timestamptz '2026-11-22 12:00:00+00',
    null, null
  ),
  (
    'f0730000-0000-0000-0000-0000000000a4',
    'P9LQ2T',
    'f0730000-0000-0000-0000-000000000001',
    'Ada',
    'f0730000-0000-0000-0000-0000000000b1',
    'f0730000-0000-0000-0000-0000000000e1',
    'collected', 30, 0.40, 12,
    timestamptz '2026-11-21 12:00:00+00',
    null, null
  ),
  (
    'f0730000-0000-0000-0000-0000000000a5',
    'R5V8NK',
    'f0730000-0000-0000-0000-000000000002',
    'Other',
    'f0730000-0000-0000-0000-0000000000b1',
    'f0730000-0000-0000-0000-0000000000e1',
    'reserved', 15, 0.40, 6,
    timestamptz '2026-11-23 12:30:00+00',
    null, null
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values (
  'f0730000-0000-0000-0000-0000000000a1',
  'f0730000-0000-0000-0000-0000000000c1',
  'Croissant box', 15, 40, 1, 15
);

select set_config('request.jwt.claims', '{}', true);
select is(pg_temp.orders_error('active'), 'SI001', 'a caller with no session is rejected');

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0730000-0000-0000-0000-000000000010',
    'role', 'authenticated'
  )::text,
  true
);
select is(pg_temp.orders_error('active'), 'SI001', 'a restaurant login cannot list customer orders');

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0730000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select is(pg_temp.orders_error('everything'), 'SI001', 'an unknown scope is rejected');

select is(
  jsonb_array_length(public.my_orders('active')),
  1,
  'active is the reserved order only'
);
select is(
  public.my_orders('active')->0->>'id',
  'f0730000-0000-0000-0000-0000000000a1',
  'the other customer is not included'
);
select is(
  public.my_orders('active')->0->>'restaurant_name',
  'Olive Grove Bakery',
  'the restaurant name is included'
);
select is(
  round((public.my_orders('active')->0->>'lat')::numeric, 2),
  24.45,
  'the restaurant latitude is included'
);
select is(
  (public.my_orders('active')->0->'items'->0->>'quantity')::int,
  1,
  'the item quantity is included'
);
select is(
  public.my_orders('active')->0->>'cancel_reason',
  null,
  'a reserved order has no cancel reason'
);

select is(jsonb_array_length(public.my_orders_page('active',null,null,null)),1,'active page');
select ok(public.my_orders_page('active',null,null,null)->0 ? 'server_now','server time for countdown');
with first_row as (select public.my_orders_page('past',null,null,null)->0 as r)
select is(jsonb_array_length(public.my_orders_page('past',(r->>'reserved_at')::timestamptz,
  (r->>'id')::uuid,null)),2,'cursor skips the first row') from first_row;

select is(jsonb_array_length(public.my_orders('past')), 3, 'past holds the finished orders');
select is(
  public.my_orders('past')->0->>'status',
  'cancelled',
  'past is newest first'
);
select is(
  public.my_orders('past')->0->>'cancel_reason',
  'sold_out',
  'a cancellation keeps its reason'
);
select is(
  public.my_orders('past')->1->>'status',
  'expired',
  'an expired order is in the past'
);
select is(
  public.my_orders('past')->2->>'status',
  'collected',
  'a collected order is in the past'
);

select * from finish();
rollback;
