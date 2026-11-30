begin;
select plan(8);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
) values (
  '00000000-0000-0000-0000-000000000000',
  'f0640000-0000-0000-0000-000000000001',
  'authenticated', 'authenticated', 'page@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

insert into public.restaurants (
  id, user_id, name, login_email, area_id, address, location
) values (
  'f0640000-0000-0000-0000-0000000000a1',
  'f0640000-0000-0000-0000-000000000001',
  'Olive Grove Bakery',
  'page@example.com',
  16,
  'Shams Boutik',
  extensions.st_setsrid(extensions.st_makepoint(54.40784, 24.49360), 4326)::extensions.geography
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0640000-0000-0000-0000-0000000000a1', 1, '07:00', '22:00', false);

insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
values (
  'f0640000-0000-0000-0000-0000000000a1',
  '2026-11-23',
  '2026-11-23 16:00:00+00',
  '2026-11-23 17:30:00+00'
);

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status, photo_path
) values
  (
    'f0640000-0000-0000-0000-0000000000b1',
    'f0640000-0000-0000-0000-0000000000a1', '2026-11-23',
    'Croissant box', 6, 40, 15, 6, 2, 'live', 'olive/croissant.jpg'
  ),
  (
    'f0640000-0000-0000-0000-0000000000b2',
    'f0640000-0000-0000-0000-0000000000a1', '2026-11-23',
    'Draft loaf', 6, 20, 8, 3, 0, 'draft', null
  );

insert into public.listing_tags (listing_id, tag_id)
values ('f0640000-0000-0000-0000-0000000000b1', 1);

select is(
  public.restaurant_detail('f0640000-0000-0000-0000-0000000000a1') ->> 'name',
  'Olive Grove Bakery',
  'detail returns the restaurant'
);

select is(
  round(
    (
      public.restaurant_detail('f0640000-0000-0000-0000-0000000000a1') ->> 'lat'
    )::numeric,
    5
  ),
  24.49360,
  'detail returns the latitude for directions'
);

select is(
  public.restaurant_detail('f0640000-0000-0000-0000-0000000000a1') ->> 'opens_at',
  '07:00',
  'detail returns today''s opening time'
);

select is(
  public.restaurant_detail('00000000-0000-0000-0000-000000000000'::uuid),
  null,
  'a missing restaurant returns null'
);

select is(
  (
    select jsonb_array_length(
      public.restaurant_listings('f0640000-0000-0000-0000-0000000000a1') -> 'listings'
    )
  ),
  1,
  'only a visible listing is returned'
);

select is(
  (
    public.restaurant_listings('f0640000-0000-0000-0000-0000000000a1')
      -> 'listings' -> 0 ->> 'available'
  )::int,
  4,
  'available is quantity minus reserved'
);

select is(
  (
    public.restaurant_listings('f0640000-0000-0000-0000-0000000000a1')
      ->> 'max_units_per_listing'
  )::int,
  (public.setting('max_units_per_listing') #>> '{}')::int,
  'the per-listing limit comes from app_settings'
);

select ok(
  has_function_privilege('anon', 'public.restaurant_detail(uuid)', 'execute')
    and has_function_privilege('anon', 'public.restaurant_listings(uuid)', 'execute')
    and not has_function_privilege('public', 'public.restaurant_detail(uuid)', 'execute')
    and not has_function_privilege('public', 'public.restaurant_listings(uuid)', 'execute'),
  'guests can call the page functions and public cannot'
);

select * from finish();
rollback;
