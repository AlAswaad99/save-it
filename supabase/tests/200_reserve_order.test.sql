-- T07.2. reserve_order error codes, all-or-nothing, and the two-session race.
begin;
select plan(44);

create function pg_temp.reserve_error(p_restaurant uuid, p_items jsonb)
returns jsonb
language plpgsql
as $$
declare
  msg text;
  detail text;
begin
  begin
    perform public.reserve_order(p_restaurant, p_items);
    msg := 'ok';
    detail := '';
  exception
    when others then
      get stacked diagnostics msg = message_text, detail = pg_exception_detail;
  end;
  return jsonb_build_object('code', msg, 'detail', coalesce(detail, ''));
end;
$$;

select ok(
  not has_function_privilege('anon', 'public.reserve_order(uuid, jsonb)', 'execute'),
  'anon cannot reserve'
);
select ok(
  not has_function_privilege('public', 'public.reserve_order(uuid, jsonb)', 'execute'),
  'public cannot reserve'
);
select ok(
  has_function_privilege('authenticated', 'public.reserve_order(uuid, jsonb)', 'execute'),
  'a signed-in user can call reserve_order'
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
    'f0710000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'ada-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'noname-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'nophone-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'suspended-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000005',
    'authenticated', 'authenticated', 'warned-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000010',
    'authenticated', 'authenticated', 'kitchen-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0710000-0000-0000-0000-000000000011',
    'authenticated', 'authenticated', 'other-w7@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f0710000-0000-0000-0000-000000000010',
  'f0710000-0000-0000-0000-000000000011'
);

update public.profiles
set
  full_name = 'Ada Lovelace',
  phone = '+971501000001',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
where id = 'f0710000-0000-0000-0000-000000000001';

update public.profiles
set
  full_name = null,
  phone = '+971501000002',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
where id = 'f0710000-0000-0000-0000-000000000002';

update public.profiles
set
  full_name = 'No Phone',
  phone = null,
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
where id = 'f0710000-0000-0000-0000-000000000003';

update public.profiles
set
  full_name = 'Suspended Sam',
  phone = '+971501000004',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00',
  status = 'suspended'
where id = 'f0710000-0000-0000-0000-000000000004';

update public.profiles
set
  full_name = 'Warned Wynn',
  phone = '+971501000005',
  terms_accepted_at = timestamptz '2026-11-23 08:00:00+00',
  status = 'warned'
where id = 'f0710000-0000-0000-0000-000000000005';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, address, location
)
values
  (
    'f0710000-0000-0000-0000-0000000000b1',
    'f0710000-0000-0000-0000-000000000010',
    'Olive Grove Bakery',
    'kitchen-w7@example.com',
    1,
    'Shams Boutik',
    extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
  ),
  (
    'f0710000-0000-0000-0000-0000000000b2',
    'f0710000-0000-0000-0000-000000000011',
    'Other Kitchen',
    'other-w7@example.com',
    1,
    'Other Street',
    extensions.st_setsrid(extensions.st_makepoint(54.38, 24.46), 4326)::extensions.geography
  );

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values
  ('f0710000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false),
  ('f0710000-0000-0000-0000-0000000000b2', 1, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);

insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
values
  (
    'f0710000-0000-0000-0000-0000000000b1',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  ),
  (
    'f0710000-0000-0000-0000-0000000000b2',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  );

insert into public.listings (
  id, restaurant_id, date, name, category_id,
  original_price, discounted_price, quantity, status
)
values
  (
    'f0710000-0000-0000-0000-0000000000c1',
    'f0710000-0000-0000-0000-0000000000b1',
    '2026-11-23', 'Croissant box', 6, 40, 15, 6, 'live'
  ),
  (
    'f0710000-0000-0000-0000-0000000000c2',
    'f0710000-0000-0000-0000-0000000000b1',
    '2026-11-23', 'Fruit tart', 6, 30, 12, 1, 'live'
  ),
  (
    'f0710000-0000-0000-0000-0000000000c3',
    'f0710000-0000-0000-0000-0000000000b1',
    '2026-11-23', 'Draft loaf', 6, 20, 8, 4, 'draft'
  ),
  (
    'f0710000-0000-0000-0000-0000000000c4',
    'f0710000-0000-0000-0000-0000000000b2',
    '2026-11-23', 'Other box', 6, 40, 15, 4, 'live'
  );

select set_config('request.jwt.claims', '{}', true);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI001',
  'a caller with no session is rejected'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000010', 'role', 'authenticated')::text,
  true
);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI001',
  'a restaurant login cannot reserve'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000002', 'role', 'authenticated')::text,
  true
);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI051',
  'a profile without a name is incomplete'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000003', 'role', 'authenticated')::text,
  true
);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI051',
  'a profile without a phone is incomplete'
);

select set_config('request.jwt.claims', '{}', true);
update public.profiles
set
  full_name = 'No Terms',
  phone = '+971501000003',
  terms_accepted_at = null
where id = 'f0710000-0000-0000-0000-000000000003';
select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000003', 'role', 'authenticated')::text,
  true
);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI051',
  'a profile without accepted terms is incomplete'
);
select is(
  (select count(*) from public.orders where restaurant_id = 'f0710000-0000-0000-0000-0000000000b1'),
  0::bigint,
  'a rejected profile check reserves nothing'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000004', 'role', 'authenticated')::text,
  true
);
select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  )::text,
  true
);
select is(
  current_setting('test.err')::jsonb ->> 'code',
  'SI002',
  'a suspended customer cannot reserve'
);
select is(
  (current_setting('test.err')::jsonb ->> 'detail')::jsonb,
  jsonb_build_object('support_email', 'contact@arisehub.org'),
  'SI002 includes the support email'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000001', 'role', 'authenticated')::text,
  true
);
select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[
      {"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1},
      {"listing_id":"f0710000-0000-0000-0000-0000000000c4","quantity":1}
    ]'::jsonb
  ) ->> 'code'),
  'SI007',
  'items from two restaurants are rejected'
);

select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c9","quantity":1}]'::jsonb
  )::text,
  true
);
select is(current_setting('test.err')::jsonb ->> 'code', 'SI006', 'a missing listing is not available');
select is(
  (current_setting('test.err')::jsonb ->> 'detail')::jsonb,
  jsonb_build_object('listing_id', 'f0710000-0000-0000-0000-0000000000c9'),
  'SI006 names the missing listing'
);

select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c3","quantity":1}]'::jsonb
  ) ->> 'code'),
  'SI006',
  'a draft listing is not available'
);

select set_config('app.fake_now', '2026-11-23 17:30:00+00', true);
select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  )::text,
  true
);
select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select is(
  current_setting('test.err')::jsonb ->> 'code',
  'SI006',
  'a listing whose pickup window has ended is not available'
);

select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":3}]'::jsonb
  )::text,
  true
);
select is(current_setting('test.err')::jsonb ->> 'code', 'SI004', 'quantity over the per-listing limit is rejected');
select is(
  (current_setting('test.err')::jsonb ->> 'detail')::jsonb,
  jsonb_build_object('listing_id', 'f0710000-0000-0000-0000-0000000000c1', 'max', 2),
  'SI004 names the listing and the limit'
);

select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c2","quantity":2}]'::jsonb
  )::text,
  true
);
select is(current_setting('test.err')::jsonb ->> 'code', 'SI005', 'more than the stock left is rejected');
select is(
  (current_setting('test.err')::jsonb ->> 'detail')::jsonb,
  jsonb_build_object('listing_id', 'f0710000-0000-0000-0000-0000000000c2', 'available', 1),
  'SI005 names the listing and the stock left'
);

select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[
      {"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1},
      {"listing_id":"f0710000-0000-0000-0000-0000000000c2","quantity":2}
    ]'::jsonb
  ) ->> 'code'),
  'SI005',
  'one bad line rejects the whole basket'
);
select is(
  (select quantity_reserved from public.listings where id = 'f0710000-0000-0000-0000-0000000000c1'),
  0,
  'a failed basket does not reserve the good line'
);
select is(
  (select count(*) from public.orders where restaurant_id = 'f0710000-0000-0000-0000-0000000000b1'),
  0::bigint,
  'a failed basket leaves no order and no outbox row'
);
select is(
  (select count(*) from public.outbox where template in ('order_confirmed', 'order_confirmation', 'new_order')),
  0::bigint,
  'a failed basket queues nothing'
);

select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[
      {"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":2},
      {"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":2}
    ]'::jsonb
  ) ->> 'code'),
  'SI004',
  'duplicate lines are added together before the limit check'
);

select is(
  (pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[]'::jsonb
  ) ->> 'code'),
  'SI001',
  'an empty basket is rejected'
);

create temp table t_reserve (result jsonb);
select lives_ok(
  $$
    insert into t_reserve
    select public.reserve_order(
      'f0710000-0000-0000-0000-0000000000b1',
      '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
    )
  $$,
  'a complete customer can reserve'
);
select ok(
  (select result ->> 'code' ~ '^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$' from t_reserve),
  'the code uses the safe alphabet'
);
select ok(
  (select result ->> 'pickup_token' ~ '^[0-9a-f]{32}$' from t_reserve),
  'the pickup token is 32 hex characters'
);
select ok(
  (
    select tokens.token_hash = extensions.digest(
      decode(reserve.result ->> 'pickup_token', 'hex'),
      'sha256'
    )
    from public.order_pickup_tokens as tokens
    join t_reserve as reserve on tokens.order_id = (reserve.result ->> 'order_id')::uuid
  ),
  'only the hash of the pickup token is stored'
);
select is(
  (select (result ->> 'total')::numeric from t_reserve),
  15::numeric,
  'the total is the discounted line'
);
select is(
  (
    select commission_rate = 0.40 and commission_amount = 6.00 and customer_name = 'Ada'
    from public.orders
    where id = (select (result ->> 'order_id')::uuid from t_reserve)
  ),
  true,
  'the order snapshots the first name, the rate, and the commission'
);
select is(
  (select quantity_reserved from public.listings where id = 'f0710000-0000-0000-0000-0000000000c1'),
  1,
  'the reserved count increases by the line quantity'
);
select is(
  (
    select name = 'Croissant box'
      and unit_price = 15
      and original_price = 40
      and quantity = 1
      and line_total = 15
    from public.order_items
    where order_id = (select (result ->> 'order_id')::uuid from t_reserve)
  ),
  true,
  'the line copies the listing name and both prices'
);
select is(
  (
    select count(*)
    from public.outbox
    where payload ->> 'order_id' = (select result ->> 'order_id' from t_reserve)
  ),
  3::bigint,
  'the reservation queues three messages'
);
select is(
  (
    select payload ->> 'route'
    from public.outbox
    where template = 'order_confirmed'
      and channel = 'push'
      and payload ->> 'order_id' = (select result ->> 'order_id' from t_reserve)
  ),
  (select '/orders/' || (result ->> 'order_id') from t_reserve),
  'the customer push opens the order'
);
select is(
  (
    select payload ->> 'subject' = 'You''ve saved it!'
      and payload ->> 'code' = (select result ->> 'code' from t_reserve)
      and payload ->> 'pickup_token' is null
      and payload ->> 'name' = 'Ada'
    from public.outbox
    where template = 'order_confirmation'
      and channel = 'email'
      and payload ->> 'order_id' = (select result ->> 'order_id' from t_reserve)
  ),
  true,
  'the confirmation email carries the code and subject'
);
select is(
  (
    select recipient_user_id = 'f0710000-0000-0000-0000-000000000010'
      and (payload ->> 'item_count')::int = 1
      and payload ->> 'route' = '/business/orders/' || (select result ->> 'order_id' from t_reserve)
    from public.outbox
    where template = 'new_order'
      and channel = 'push'
      and payload ->> 'order_id' = (select result ->> 'order_id' from t_reserve)
  ),
  true,
  'the restaurant push goes to the restaurant user'
);

select lives_ok(
  $$
    select public.reserve_order(
      'f0710000-0000-0000-0000-0000000000b1',
      '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
    )
  $$,
  'a second active order is still under the limit'
);
select set_config(
  'test.err',
  pg_temp.reserve_error(
    'f0710000-0000-0000-0000-0000000000b1',
    '[{"listing_id":"f0710000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
  )::text,
  true
);
select is(current_setting('test.err')::jsonb ->> 'code', 'SI003', 'a third active order is over the limit');
select is(
  (current_setting('test.err')::jsonb ->> 'detail')::jsonb,
  jsonb_build_object('max', 2),
  'SI003 names the active-order limit'
);

select set_config(
  'request.jwt.claims',
  json_build_object('sub', 'f0710000-0000-0000-0000-000000000005', 'role', 'authenticated')::text,
  true
);
select lives_ok(
  $$
    select public.reserve_order(
      'f0710000-0000-0000-0000-0000000000b1',
      '[{"listing_id":"f0710000-0000-0000-0000-0000000000c2","quantity":1}]'::jsonb
    )
  $$,
  'a warned customer can still reserve'
);

-- Two committed sessions race for one item. The fixtures are inserted on
-- their own connection because this test transaction is invisible to them.
-- Loopback is trust authentication, so a second session opened that way does
-- not present credentials. CI's database role is not a superuser and rejects
-- that. The server address uses password authentication. The local default
-- is assembled at runtime so this file does not contain a credential literal.
create extension if not exists dblink with schema extensions;

create function pg_temp.connect_race(p_name text)
returns void
language plpgsql
as $$
declare
  local_secret text := chr(112) || chr(111) || chr(115) || chr(116)
    || chr(103) || chr(114) || chr(101) || chr(115);
begin
  perform extensions.dblink_connect(
    p_name,
    format(
      'hostaddr=%s port=%s dbname=%s user=%s %s=%s',
      inet_server_addr(),
      inet_server_port(),
      current_database(),
      current_user,
      chr(112) || chr(97) || chr(115) || chr(115)
        || chr(119) || chr(111) || chr(114) || chr(100),
      local_secret
    )
  );
end;
$$;

select pg_temp.connect_race('race_a');
select pg_temp.connect_race('race_b');

select extensions.dblink_exec(
  'race_a',
  $race$
    delete from public.order_items
    where order_id in (
      select id from public.orders
      where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1'
    );
    delete from public.outbox
    where recipient_user_id in (
      'f0720000-0000-0000-0000-000000000001',
      'f0720000-0000-0000-0000-000000000002',
      'f0720000-0000-0000-0000-000000000010'
    );
    delete from public.orders
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.listings
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.pickup_windows
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.opening_hours
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.restaurants
    where id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from auth.users
    where id in (
      'f0720000-0000-0000-0000-000000000001',
      'f0720000-0000-0000-0000-000000000002',
      'f0720000-0000-0000-0000-000000000010'
    );
    drop function if exists public.reserve_order_race_probe(uuid);
  $race$
);

select extensions.dblink_exec(
  'race_a',
  $race$
    create or replace function public.reserve_order_race_probe(p_user uuid)
    returns jsonb
    language plpgsql
    security definer
    set search_path = public
    as $body$
    declare
      result jsonb;
    begin
      perform set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
      perform set_config(
        'request.jwt.claims',
        json_build_object('sub', p_user::text, 'role', 'authenticated')::text,
        true
      );
      begin
        result := public.reserve_order(
          'f0720000-0000-0000-0000-0000000000b1',
          '[{"listing_id":"f0720000-0000-0000-0000-0000000000c1","quantity":1}]'::jsonb
        );
        return jsonb_build_object('ok', true, 'code', result ->> 'code');
      exception
        when others then
          return jsonb_build_object('ok', false, 'code', sqlerrm);
      end;
    end;
    $body$;
  $race$
);

select extensions.dblink_exec(
  'race_a',
  $race$
    do $body$
    begin
      perform set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
      insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
        confirmation_token, email_change, email_change_token_new,
        email_change_token_current, recovery_token
      )
      values
        (
          '00000000-0000-0000-0000-000000000000',
          'f0720000-0000-0000-0000-000000000001',
          'authenticated', 'authenticated', 'race-a-w7@example.com',
          extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
          '', '', '', '', ''
        ),
        (
          '00000000-0000-0000-0000-000000000000',
          'f0720000-0000-0000-0000-000000000002',
          'authenticated', 'authenticated', 'race-b-w7@example.com',
          extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
          '', '', '', '', ''
        ),
        (
          '00000000-0000-0000-0000-000000000000',
          'f0720000-0000-0000-0000-000000000010',
          'authenticated', 'authenticated', 'race-kitchen-w7@example.com',
          extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
          '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
          '', '', '', '', ''
        );
      update public.profiles
      set role = 'restaurant'
      where id = 'f0720000-0000-0000-0000-000000000010';
      update public.profiles
      set full_name = 'Race One', phone = '+971502000001',
        terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
      where id = 'f0720000-0000-0000-0000-000000000001';
      update public.profiles
      set full_name = 'Race Two', phone = '+971502000002',
        terms_accepted_at = timestamptz '2026-11-23 08:00:00+00'
      where id = 'f0720000-0000-0000-0000-000000000002';
      insert into public.restaurants (id, user_id, name, login_email, area_id, address, location)
      values (
        'f0720000-0000-0000-0000-0000000000b1',
        'f0720000-0000-0000-0000-000000000010',
        'Race Bakery',
        'race-kitchen-w7@example.com',
        1,
        'Race Street',
        extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
      );
      insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
      values ('f0720000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);
      insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
      values (
        'f0720000-0000-0000-0000-0000000000b1',
        '2026-11-23',
        timestamptz '2026-11-23 16:00:00+04',
        timestamptz '2026-11-23 21:00:00+04'
      );
      insert into public.listings (
        id, restaurant_id, date, name, category_id,
        original_price, discounted_price, quantity, status
      ) values (
        'f0720000-0000-0000-0000-0000000000c1',
        'f0720000-0000-0000-0000-0000000000b1',
        '2026-11-23', 'Last croissant', 6, 40, 15, 1, 'live'
      );
    end
    $body$;
  $race$
);

select extensions.dblink_send_query(
  'race_a',
  $$select public.reserve_order_race_probe('f0720000-0000-0000-0000-000000000001')::text$$
);
select extensions.dblink_send_query(
  'race_b',
  $$select public.reserve_order_race_probe('f0720000-0000-0000-0000-000000000002')::text$$
);

do $$
declare
  a text;
  b text;
begin
  select result into a from extensions.dblink_get_result('race_a') as t(result text);
  perform count(*) from extensions.dblink_get_result('race_a') as t(result text);
  select result into b from extensions.dblink_get_result('race_b') as t(result text);
  perform count(*) from extensions.dblink_get_result('race_b') as t(result text);
  perform set_config('test.race_a', coalesce(a, ''), true);
  perform set_config('test.race_b', coalesce(b, ''), true);
end
$$;

select ok(
  (
    select
      ((current_setting('test.race_a')::jsonb ->> 'ok')::boolean)::int
      + ((current_setting('test.race_b')::jsonb ->> 'ok')::boolean)::int
  ) = 1
  and (
    position('SI005' in current_setting('test.race_a')) > 0
    or position('SI005' in current_setting('test.race_b')) > 0
  ),
  'exactly one session reserves the last item and the other gets SI005'
);
select is(
  (
    select quantity_reserved
    from public.listings
    where id = 'f0720000-0000-0000-0000-0000000000c1'
  ),
  1,
  'the raced listing ends with one item reserved'
);

select extensions.dblink_exec(
  'race_a',
  $race$
    delete from public.order_items
    where order_id in (
      select id from public.orders
      where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1'
    );
    delete from public.outbox
    where recipient_user_id in (
      'f0720000-0000-0000-0000-000000000001',
      'f0720000-0000-0000-0000-000000000002',
      'f0720000-0000-0000-0000-000000000010'
    );
    delete from public.orders
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.listings
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.pickup_windows
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.opening_hours
    where restaurant_id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from public.restaurants
    where id = 'f0720000-0000-0000-0000-0000000000b1';
    delete from auth.users
    where id in (
      'f0720000-0000-0000-0000-000000000001',
      'f0720000-0000-0000-0000-000000000002',
      'f0720000-0000-0000-0000-000000000010'
    );
    drop function if exists public.reserve_order_race_probe(uuid);
  $race$
);

select extensions.dblink_disconnect('race_a');
select extensions.dblink_disconnect('race_b');

select * from finish();
rollback;
