-- T08.6. Deletion is blocked by a reserved order. Otherwise the name goes and the money stays.

begin;
select plan(18);

create function pg_temp.delete_failure()
returns jsonb
language plpgsql
as $$
declare
  msg text;
  detail text;
begin
  begin
    perform public.delete_own_account();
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
  not has_function_privilege('anon', 'public.delete_own_account()', 'execute'),
  'anon cannot delete an account'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.delete_own_account()',
    'execute'
  ),
  'a signed-in user can call delete_own_account'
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
    'f0860000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'active-order@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0860000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'leaving@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0860000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'kitchen-delete@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0860000-0000-0000-0000-000000000004',
    'authenticated', 'authenticated', 'still-here@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0860000-0000-0000-0000-000000000003';

insert into public.restaurants (
  id, user_id, name, login_email, area_id, location
)
values (
  'f0860000-0000-0000-0000-0000000000b1',
  'f0860000-0000-0000-0000-000000000003',
  'Olive Grove Bakery',
  'kitchen-delete@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values (
  'f0860000-0000-0000-0000-0000000000a1',
  'f0860000-0000-0000-0000-0000000000b1',
  date '2026-11-23',
  '2026-11-23 12:00:00+00',
  '2026-11-23 17:00:00+00'
);

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
)
values (
  'f0860000-0000-0000-0000-0000000000c1',
  'f0860000-0000-0000-0000-0000000000b1',
  date '2026-11-23',
  'Soup', 6, 40, 15, 4, 0, 'live'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, reserved_at
)
values
  (
    'f0860000-0000-0000-0000-0000000000e1', 'RSV2A3',
    'f0860000-0000-0000-0000-000000000001', 'Sara',
    'f0860000-0000-0000-0000-0000000000b1',
    'f0860000-0000-0000-0000-0000000000a1',
    'reserved', 12, 0.4000, 4.80, '2026-11-23 12:00:00+00'
  ),
  (
    'f0860000-0000-0000-0000-0000000000e2', 'RSV2B3',
    'f0860000-0000-0000-0000-000000000001', 'Sara',
    'f0860000-0000-0000-0000-0000000000b1',
    'f0860000-0000-0000-0000-0000000000a1',
    'reserved', 20, 0.4000, 8, '2026-11-23 13:00:00+00'
  ),
  (
    'f0860000-0000-0000-0000-0000000000e3', 'CLD234',
    'f0860000-0000-0000-0000-000000000002', 'Nora',
    'f0860000-0000-0000-0000-0000000000b1',
    'f0860000-0000-0000-0000-0000000000a1',
    'collected', 18.50, 0.4000, 7.40, '2026-11-23 11:00:00+00'
  ),
  (
    'f0860000-0000-0000-0000-0000000000e4', 'KPT234',
    'f0860000-0000-0000-0000-000000000004', 'Lina',
    'f0860000-0000-0000-0000-0000000000b1',
    'f0860000-0000-0000-0000-0000000000a1',
    'collected', 9, 0.4000, 3.60, '2026-11-23 11:30:00+00'
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values (
  'f0860000-0000-0000-0000-0000000000e3',
  'f0860000-0000-0000-0000-0000000000c1',
  'Soup', 18.50, 40, 1, 18.50
);

insert into public.device_tokens (user_id, token, platform)
values (
  'f0860000-0000-0000-0000-000000000002',
  'leaving-phone',
  'android'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0860000-0000-0000-0000-000000000003',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  pg_temp.delete_failure() ->> 'code',
  'SI001',
  'a restaurant cannot delete a customer account'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0860000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  pg_temp.delete_failure() ->> 'code',
  'SI060',
  'a reserved order blocks deletion'
);
select is(
  (pg_temp.delete_failure() ->> 'detail')::jsonb,
  jsonb_build_object('order_id', 'f0860000-0000-0000-0000-0000000000e2'),
  'the block names the newest reserved order'
);
select is(
  (select customer_name from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e2'),
  'Sara',
  'a blocked delete leaves the order name'
);
select ok(
  exists (
    select 1 from auth.users
    where id = 'f0860000-0000-0000-0000-000000000001'
  ),
  'a blocked delete leaves the login'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0860000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select lives_ok(
  $$select public.delete_own_account()$$,
  'a customer with no reserved order can delete the account'
);
select is(
  (select customer_name from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e3'),
  'Deleted customer',
  'the order shows Deleted customer'
);
select ok(
  (select customer_id is null from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e3'),
  'the order is no longer tied to a login'
);
select is(
  (select total from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e3'),
  18.50::numeric,
  'the order total is unchanged'
);
select is(
  (select commission_amount from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e3'),
  7.40::numeric,
  'the commission is unchanged'
);
select is(
  (select status::text from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e3'),
  'collected',
  'the order status is unchanged'
);
select is(
  (select name from public.order_items
    where order_id = 'f0860000-0000-0000-0000-0000000000e3'),
  'Soup',
  'the order items are unchanged'
);
select is(
  (select customer_name from public.orders
    where id = 'f0860000-0000-0000-0000-0000000000e4'),
  'Lina',
  'another customer''s order is left alone'
);
select ok(
  not exists (
    select 1 from auth.users
    where id = 'f0860000-0000-0000-0000-000000000002'
  ),
  'the login is deleted'
);
select ok(
  not exists (
    select 1 from public.profiles
    where id = 'f0860000-0000-0000-0000-000000000002'
  ),
  'the profile is deleted'
);
select ok(
  not exists (
    select 1 from public.device_tokens
    where user_id = 'f0860000-0000-0000-0000-000000000002'
  ),
  'the device token is deleted'
);

select * from finish();
rollback;
