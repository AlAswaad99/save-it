-- T08.1. confirm_pickup result types, the QR token, and the miss lock (BM-09).
begin;
select plan(26);

create function pg_temp.pickup_error(p_code text)
returns jsonb
language plpgsql
as $$
declare
  msg text;
  detail text;
  result jsonb;
begin
  begin
    result := public.confirm_pickup(p_code);
    if result ? 'error' then
      msg := result ->> 'error';
      detail := coalesce(result ->> 'detail', '');
    else
      msg := 'ok';
      detail := '';
    end if;
  exception
    when others then
      get stacked diagnostics msg = message_text, detail = pg_exception_detail;
  end;
  return jsonb_build_object('code', msg, 'detail', coalesce(detail, ''));
end;
$$;

create function pg_temp.misses(n int)
returns void
language plpgsql
as $$
declare
  i int;
begin
  for i in 1..n loop
    begin
      perform public.confirm_pickup('NPE222');
    exception
      when others then
        null;
    end;
  end loop;
end;
$$;

select ok(
  not has_function_privilege('anon', 'public.confirm_pickup(text)', 'execute'),
  'anon cannot confirm a pickup'
);
select ok(
  not has_function_privilege('public', 'public.confirm_pickup(text)', 'execute'),
  'public cannot confirm a pickup'
);
select ok(
  has_function_privilege('authenticated', 'public.confirm_pickup(text)', 'execute'),
  'a signed-in user can call confirm_pickup'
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
    'f0810000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-pick@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0810000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'kitchen-a@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0810000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'kitchen-b@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f0810000-0000-0000-0000-000000000002',
  'f0810000-0000-0000-0000-000000000003'
);

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values
  (
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-000000000002',
    'Olive Grove Bakery',
    'kitchen-a@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
  ),
  (
    'f0810000-0000-0000-0000-0000000000b2',
    'f0810000-0000-0000-0000-000000000003',
    'Other Kitchen',
    'kitchen-b@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.38, 24.46), 4326)::extensions.geography
  );

select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);

insert into public.listings (
  id, restaurant_id, date, name, category_id,
  original_price, discounted_price, quantity, status
)
values (
  'f0810000-0000-0000-0000-0000000000c1',
  'f0810000-0000-0000-0000-0000000000b1',
  '2026-11-23', 'Croissant box', 6, 40, 15, 4, 'draft'
);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f0810000-0000-0000-0000-0000000000d1',
    'f0810000-0000-0000-0000-0000000000b1',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  ),
  (
    'f0810000-0000-0000-0000-0000000000d2',
    'f0810000-0000-0000-0000-0000000000b2',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, cancel_reason
)
values
  (
    'f0810000-0000-0000-0000-0000000000e1', 'EARLYX',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e2', 'WNDX22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e3', 'GNEX22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'expired', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e4', 'LATER2',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'cancelled', 15, 0.4000, 6, 'sold_out'
  ),
  (
    'f0810000-0000-0000-0000-0000000000e5', 'DNEX22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e6', 'PTHER2',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b2',
    'f0810000-0000-0000-0000-0000000000d2',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e7', 'TKEN22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e8', 'CASE22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000e9', 'SUSP22',
    'f0810000-0000-0000-0000-000000000001', 'Ada',
    'f0810000-0000-0000-0000-0000000000b1',
    'f0810000-0000-0000-0000-0000000000d1',
    'reserved', 15, 0.4000, 6, null
  ),
  (
    'f0810000-0000-0000-0000-0000000000ea', 'LCK222',
    'f0810000-0000-0000-0000-000000000001', 'Bea',
    'f0810000-0000-0000-0000-0000000000b2',
    'f0810000-0000-0000-0000-0000000000d2',
    'reserved', 12, 0.4000, 4.80, null
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values (
  'f0810000-0000-0000-0000-0000000000e2',
  'f0810000-0000-0000-0000-0000000000c1',
  'Croissant box', 15, 40, 1, 15
);

insert into public.order_pickup_tokens (order_id, token_hash)
values (
  'f0810000-0000-0000-0000-0000000000e7',
  extensions.digest(decode('00112233445566778899aabbccddeeff', 'hex'), 'sha256')
);

select throws_ok(
  $$select public.confirm_pickup('WNDX22')$$,
  'P0001',
  'SI001',
  'a caller with no session is rejected'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0810000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select throws_ok(
  $$select public.confirm_pickup('WNDX22')$$,
  'P0001',
  'SI001',
  'a customer cannot confirm a pickup'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0810000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);
select is(
  (pg_temp.pickup_error('EARLYX') ->> 'code'),
  'SI034',
  'before the window the code is too early'
);

select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);
select is(
  (pg_temp.pickup_error('GNEX22') ->> 'code'),
  'SI032',
  'an expired order stays expired'
);
select is(
  (pg_temp.pickup_error('LATER2') ->> 'code'),
  'SI033',
  'a cancelled order is cancelled'
);
select is(
  (pg_temp.pickup_error('PTHER2') ->> 'code'),
  'SI030',
  'another restaurant''s code looks unknown'
);
select is(
  (pg_temp.pickup_error('NPE222') ->> 'code'),
  'SI030',
  'an unknown code is not found'
);

select lives_ok(
  $$select public.confirm_pickup('wn dx22')$$,
  'typing ignores spaces and case'
);
select is(
  (select status from public.orders where id = 'f0810000-0000-0000-0000-0000000000e2'),
  'collected',
  'a code inside the window collects the order'
);
select is(
  (select collected_at from public.orders where id = 'f0810000-0000-0000-0000-0000000000e2'),
  timestamptz '2026-11-23 13:00:00+00',
  'collected_at is the server time'
);
select is(
  (pg_temp.pickup_error('WNDX22') ->> 'code'),
  'SI031',
  'a second scan is already collected'
);

select lives_ok(
  $$select public.confirm_pickup('saveit:v1:00112233445566778899aabbccddeeff')$$,
  'the QR token collects the order'
);
select is(
  (select status from public.orders where id = 'f0810000-0000-0000-0000-0000000000e7'),
  'collected',
  'the token marks that order collected'
);
select is(
  (pg_temp.pickup_error('saveit:v1:ffffffffffffffffffffffffffffffff') ->> 'code'),
  'SI030',
  'a wrong token looks unknown'
);

delete from public.pickup_attempt_locks;

select lives_ok(
  $$select pg_temp.misses(4)$$,
  'four wrong codes are recorded'
);
select ok(
  (
    select locked_until is null
    from public.pickup_attempt_locks
    where restaurant_id = 'f0810000-0000-0000-0000-0000000000b1'
  ),
  'four misses do not pause the restaurant'
);
select lives_ok(
  $$select public.confirm_pickup('CASE22')$$,
  'a real code still works before the limit'
);
select is(
  (select count(*) from public.pickup_attempt_locks where restaurant_id = 'f0810000-0000-0000-0000-0000000000b1'),
  0::bigint,
  'a successful pickup clears the miss count'
);

update public.restaurants
set status = 'suspended'
where id = 'f0810000-0000-0000-0000-0000000000b1';
select lives_ok(
  $$select public.confirm_pickup('SUSP22')$$,
  'a suspended restaurant can still collect'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0810000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select lives_ok(
  $$select pg_temp.misses(5)$$,
  'five wrong codes reach the limit'
);
select is(
  (pg_temp.pickup_error('LCK222') ->> 'code'),
  'SI035',
  'the next attempt is paused'
);
select set_config('app.fake_now', '2026-11-23 13:02:00+00', true);
select lives_ok(
  $$select public.confirm_pickup('LCK222')$$,
  'the pause ends and the typed code works'
);
select set_config('app.fake_now', '2026-11-23 18:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0810000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  (pg_temp.pickup_error('DNEX22') ->> 'code'),
  'SI032',
  'a reserved order is expired once the window has ended'
);

select * from finish();
rollback;
