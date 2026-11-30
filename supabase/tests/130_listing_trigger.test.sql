begin;
select plan(13);

select ok(
  not has_function_privilege('anon', 'public.publish_listings(uuid[])', 'execute'),
  'anon cannot publish listings'
);
select ok(
  not has_function_privilege('anon', 'public.remove_listing(uuid)', 'execute'),
  'anon cannot remove listings'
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
    'f0540000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'diner-list@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f0540000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'kitchen-list@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id = 'f0540000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values (
  'f0540000-0000-0000-0000-0000000000b1',
  'f0540000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-list@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0540000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0540000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select throws_ok(
  $$
    insert into public.listings (
      restaurant_id, date, name, category_id, original_price, discounted_price, quantity
    ) values (
      'f0540000-0000-0000-0000-0000000000b1', '2026-11-23',
      'Too dear', 6, 40, 30, 4
    )
  $$,
  'P0001',
  'SI020',
  'a discount below the minimum is rejected'
);

do $$
declare
  detail text;
begin
  begin
    insert into public.listings (
      restaurant_id, date, name, category_id, original_price, discounted_price, quantity
    ) values (
      'f0540000-0000-0000-0000-0000000000b1', '2026-11-23',
      'Too dear', 6, 40, 30, 4
    );
  exception
    when sqlstate 'P0001' then
      get stacked diagnostics detail = pg_exception_detail;
  end;
  perform set_config('test.si020', coalesce(detail, ''), true);
end $$;

select is(
  (current_setting('test.si020', true)::jsonb ->> 'min_discount')::numeric,
  0.50,
  'SI020 reports the minimum discount from settings'
);

select throws_ok(
  $$
    insert into public.listings (
      restaurant_id, date, name, category_id, original_price, discounted_price, quantity
    ) values (
      'f0540000-0000-0000-0000-0000000000b1', '2026-11-22',
      'Yesterday', 6, 40, 15, 4
    )
  $$,
  'P0001',
  'listing_date',
  'a listing has to be for today'
);

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price, quantity
) values (
  'f0540000-0000-0000-0000-0000000000c1',
  'f0540000-0000-0000-0000-0000000000b1',
  '2026-11-23',
  'Croissant box', 6, 40, 15, 4
);

update public.listings
set quantity_reserved = 2
where id = 'f0540000-0000-0000-0000-0000000000c1';

select throws_ok(
  $$
    update public.listings
    set quantity = 1
    where id = 'f0540000-0000-0000-0000-0000000000c1'
  $$,
  'P0001',
  'SI021',
  'quantity cannot fall below the amount already reserved'
);

select throws_ok(
  $$select public.publish_listings(array['f0540000-0000-0000-0000-0000000000c1']::uuid[])$$,
  'P0001',
  'window_not_set',
  'a listing cannot go live before the window is set'
);

select public.set_pickup_window('16:00', '21:00');
select lives_ok(
  $$select public.publish_listings(array['f0540000-0000-0000-0000-0000000000c1']::uuid[])$$,
  'publish sets the draft live once the window exists'
);
select is(
  (select status::text from public.listings where id = 'f0540000-0000-0000-0000-0000000000c1'),
  'live',
  'the published listing is live'
);

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  total, commission_rate, commission_amount
) values (
  'f0540000-0000-0000-0000-0000000000d1',
  'ABC234',
  'f0540000-0000-0000-0000-000000000001',
  'Ada',
  'f0540000-0000-0000-0000-0000000000b1',
  (select id from public.pickup_windows),
  15, 0.4000, 6
);

insert into public.order_items (
  order_id, listing_id, name, unit_price, original_price, quantity, line_total
) values (
  'f0540000-0000-0000-0000-0000000000d1',
  'f0540000-0000-0000-0000-0000000000c1',
  'Croissant box', 15, 40, 1, 15
);

select lives_ok(
  $$select public.remove_listing('f0540000-0000-0000-0000-0000000000c1')$$,
  'a live listing can be removed'
);
select is(
  (select status::text from public.listings where id = 'f0540000-0000-0000-0000-0000000000c1'),
  'removed',
  'the listing is marked removed'
);
select is(
  (select count(*) from public.order_items where listing_id = 'f0540000-0000-0000-0000-0000000000c1'),
  1::bigint,
  'the reserved order keeps its item'
);

update public.restaurants
set status = 'suspended'
where id = 'f0540000-0000-0000-0000-0000000000b1';

select throws_ok(
  $$select public.publish_listings(array[]::uuid[])$$,
  'P0001',
  'SI013',
  'a paused restaurant cannot publish'
);

select * from finish();
rollback;
