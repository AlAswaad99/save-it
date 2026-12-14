-- T08.3. restaurant_orders is today's list, newest first, for this restaurant (BM-08).
begin;
select plan(12);

create function pg_temp.orders_error()
returns text
language plpgsql
as $$
declare
  msg text;
begin
  begin
    perform public.restaurant_orders();
    msg := 'ok';
  exception
    when others then
      get stacked diagnostics msg = message_text;
  end;
  return msg;
end;
$$;

select ok(
  not has_function_privilege(
    'anon',
    'public.restaurant_orders(public.order_status)',
    'execute'
  ),
  'anon cannot list restaurant orders'
);
select ok(
  not has_function_privilege(
    'public',
    'public.restaurant_orders(public.order_status)',
    'execute'
  ),
  'public cannot list restaurant orders'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.restaurant_orders(public.order_status)',
    'execute'
  ),
  'a signed-in user can call restaurant_orders'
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
    'f0830000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-list@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0830000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'kitchen-list@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0830000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'other-list@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f0830000-0000-0000-0000-000000000002',
  'f0830000-0000-0000-0000-000000000003'
);

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values
  (
    'f0830000-0000-0000-0000-0000000000b1',
    'f0830000-0000-0000-0000-000000000002',
    'Olive Grove Bakery',
    'kitchen-list@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
  ),
  (
    'f0830000-0000-0000-0000-0000000000b2',
    'f0830000-0000-0000-0000-000000000003',
    'Other Kitchen',
    'other-list@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.38, 24.46), 4326)::extensions.geography
  );

select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);

insert into public.listings (
  id, restaurant_id, date, name, category_id,
  original_price, discounted_price, quantity, status
)
values (
  'f0830000-0000-0000-0000-0000000000c1',
  'f0830000-0000-0000-0000-0000000000b1',
  '2026-11-23', 'Croissant box', 6, 40, 15, 4, 'draft'
);

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f0830000-0000-0000-0000-0000000000d1',
    'f0830000-0000-0000-0000-0000000000b1',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000d0',
    'f0830000-0000-0000-0000-0000000000b1',
    '2026-11-22',
    timestamptz '2026-11-22 16:00:00+04',
    timestamptz '2026-11-22 21:00:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000d2',
    'f0830000-0000-0000-0000-0000000000b2',
    '2026-11-23',
    timestamptz '2026-11-23 16:00:00+04',
    timestamptz '2026-11-23 21:00:00+04'
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount, cancel_reason, reserved_at
)
values
  (
    'f0830000-0000-0000-0000-0000000000e1', 'NEWER2',
    'f0830000-0000-0000-0000-000000000001', 'Sara',
    'f0830000-0000-0000-0000-0000000000b1',
    'f0830000-0000-0000-0000-0000000000d1',
    'reserved', 30, 0.4000, 12, null,
    timestamptz '2026-11-23 15:12:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000e2', 'OLDER2',
    'f0830000-0000-0000-0000-000000000001', 'Lina',
    'f0830000-0000-0000-0000-0000000000b1',
    'f0830000-0000-0000-0000-0000000000d1',
    'collected', 20, 0.4000, 8, null,
    timestamptz '2026-11-23 13:55:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000e3', 'CANCL2',
    'f0830000-0000-0000-0000-000000000001', 'Ahmed',
    'f0830000-0000-0000-0000-0000000000b1',
    'f0830000-0000-0000-0000-0000000000d1',
    'cancelled', 30, 0.4000, 12, 'sold_out',
    timestamptz '2026-11-23 12:30:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000e4', 'YDAY22',
    'f0830000-0000-0000-0000-000000000001', 'Omar',
    'f0830000-0000-0000-0000-0000000000b1',
    'f0830000-0000-0000-0000-0000000000d0',
    'reserved', 10, 0.4000, 4, null,
    timestamptz '2026-11-22 18:00:00+04'
  ),
  (
    'f0830000-0000-0000-0000-0000000000e5', 'PTHER2',
    'f0830000-0000-0000-0000-000000000001', 'Nora',
    'f0830000-0000-0000-0000-0000000000b2',
    'f0830000-0000-0000-0000-0000000000d2',
    'reserved', 12, 0.4000, 4.80, null,
    timestamptz '2026-11-23 16:00:00+04'
  );

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
)
values (
  'f0830000-0000-0000-0000-0000000000e1',
  'f0830000-0000-0000-0000-0000000000c1',
  'Croissant box', 15, 40, 2, 30
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0830000-0000-0000-0000-000000000001',
    'role', 'authenticated'
  )::text,
  true
);
select is(
  pg_temp.orders_error(),
  'SI001',
  'a customer cannot list restaurant orders'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0830000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select is(
  jsonb_array_length(public.restaurant_orders()),
  3,
  'today''s orders only'
);
select is(
  public.restaurant_orders() -> 0 ->> 'code',
  'NEWER2',
  'the newest reserved_at is first'
);
select is(
  public.restaurant_orders() -> 1 ->> 'customer_name',
  'Lina',
  'the next order follows reserved_at'
);
select is(
  public.restaurant_orders() -> 0 -> 'items' -> 0 ->> 'name',
  'Croissant box',
  'each order includes its items'
);
select is(
  public.restaurant_orders('reserved') -> 0 ->> 'code',
  'NEWER2',
  'the reserved filter keeps reserved orders'
);
select is(
  jsonb_array_length(public.restaurant_orders('reserved')),
  1,
  'the reserved filter drops the other statuses'
);
select is(
  public.restaurant_orders('cancelled') -> 0 ->> 'customer_name',
  'Ahmed',
  'the cancelled filter keeps cancelled orders'
);
select is(
  (
    select count(*)
    from jsonb_array_elements(public.restaurant_orders()) as row
    where row ->> 'code' in ('YDAY22', 'PTHER2')
  )::int,
  0,
  'yesterday and another restaurant stay out of the list'
);

select * from finish();
rollback;
