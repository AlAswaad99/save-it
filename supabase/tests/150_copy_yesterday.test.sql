begin;
select plan(8);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0560000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-copy@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0560000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location, status)
values (
  'f0560000-0000-0000-0000-0000000000b1',
  'f0560000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-copy@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography,
  'active'
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values
  ('f0560000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false),
  ('f0560000-0000-0000-0000-0000000000b1', 2, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0560000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select public.set_pickup_window('16:00', '21:00');

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, status
) values
  (
    'f0560000-0000-0000-0000-0000000000c1',
    'f0560000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Croissant box', 6, 40, 15, 6, 'live'
  ),
  (
    'f0560000-0000-0000-0000-0000000000c2',
    'f0560000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Unsold draft', 6, 20, 8, 3, 'draft'
  );

insert into public.listing_tags (listing_id, tag_id)
values ('f0560000-0000-0000-0000-0000000000c1', 1);

select set_config('app.fake_now', '2026-11-24 12:00:00+00', true);

select is(
  jsonb_array_length(public.copy_yesterday_listings()),
  1,
  'only yesterday''s live listing is copied'
);
select is(
  (
    select status::text
    from public.listings
    where copied_from_id = 'f0560000-0000-0000-0000-0000000000c1'
  ),
  'draft',
  'the copy is a draft'
);
select is(
  (
    select count(*)::int
    from public.listing_tags
    where listing_id = (
      select id
      from public.listings
      where copied_from_id = 'f0560000-0000-0000-0000-0000000000c1'
    )
  ),
  1,
  'dietary tags are copied'
);

update public.listings
set name = 'Croissant box (edited)'
where copied_from_id = 'f0560000-0000-0000-0000-0000000000c1';

select is(
  (
    select name
    from public.listings
    where copied_from_id = 'f0560000-0000-0000-0000-0000000000c1'
  ),
  'Croissant box (edited)',
  'the draft can be edited'
);

select is(
  jsonb_array_length(public.copy_yesterday_listings()),
  1,
  'a second call still returns the one draft'
);
select is(
  (
    select count(*)::int
    from public.listings
    where copied_from_id = 'f0560000-0000-0000-0000-0000000000c1'
  ),
  1,
  'running twice does not duplicate'
);

update public.restaurants
set status = 'suspended'
where id = 'f0560000-0000-0000-0000-0000000000b1';

select throws_ok(
  $$ select public.copy_yesterday_listings() $$,
  'P0001',
  'SI013',
  'a suspended restaurant cannot copy listings'
);

select ok(
  not has_function_privilege('anon', 'public.copy_yesterday_listings()', 'execute'),
  'anon cannot copy listings'
);

select * from finish();
rollback;
