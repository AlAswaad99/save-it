begin;
select plan(5);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0550000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-badges@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0550000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location, status)
values (
  'f0550000-0000-0000-0000-0000000000b1',
  'f0550000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-badges@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography,
  'active'
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0550000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0550000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select public.set_pickup_window('16:00', '21:00');

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
) values
  (
    'f0550000-0000-0000-0000-0000000000c1',
    'f0550000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Croissant box', 6, 40, 15, 6, 2, 'live'
  ),
  (
    'f0550000-0000-0000-0000-0000000000c2',
    'f0550000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Cinnamon rolls', 6, 25, 10, 2, 2, 'live'
  ),
  (
    'f0550000-0000-0000-0000-0000000000c3',
    'f0550000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Fruit tart', 6, 35, 14, 5, 0, 'draft'
  );

select is(
  (
    select item ->> 'badge'
    from jsonb_array_elements(public.my_listings()) as item
    where item ->> 'id' = 'f0550000-0000-0000-0000-0000000000c1'
  ),
  'live',
  'a live listing with stock during the window is Live'
);
select is(
  (
    select item ->> 'badge'
    from jsonb_array_elements(public.my_listings()) as item
    where item ->> 'id' = 'f0550000-0000-0000-0000-0000000000c2'
  ),
  'sold_out',
  'a listing with nothing left is Sold out'
);
select is(
  (
    select item ->> 'badge'
    from jsonb_array_elements(public.my_listings()) as item
    where item ->> 'id' = 'f0550000-0000-0000-0000-0000000000c3'
  ),
  'draft',
  'a draft stays Draft'
);

select set_config('app.fake_now', '2026-11-23 18:00:00+00', true);
select is(
  (
    select item ->> 'badge'
    from jsonb_array_elements(public.my_listings()) as item
    where item ->> 'id' = 'f0550000-0000-0000-0000-0000000000c1'
  ),
  'hidden',
  'a live listing is Hidden once the window has ended'
);

select ok(
  not has_function_privilege('anon', 'public.my_listings()', 'execute'),
  'anon cannot list the restaurant listings'
);

select * from finish();
rollback;
