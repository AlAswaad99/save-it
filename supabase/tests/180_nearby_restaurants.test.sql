begin;
select plan(15);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
select
  '00000000-0000-0000-0000-000000000000',
  fixture.user_id,
  'authenticated',
  'authenticated',
  fixture.email,
  extensions.crypt('test-password', extensions.gen_salt('bf')),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{}'::jsonb,
  now(),
  now(),
  '', '', '', '', ''
from (
  values
    ('f0610000-0000-0000-0000-000000000001'::uuid, 'near@example.com'),
    ('f0610000-0000-0000-0000-000000000002', 'mid@example.com'),
    ('f0610000-0000-0000-0000-000000000003', 'far@example.com'),
    ('f0610000-0000-0000-0000-000000000004', 'paused@example.com'),
    ('f0610000-0000-0000-0000-000000000005', 'closed@example.com'),
    ('f0610000-0000-0000-0000-000000000006', 'draft@example.com')
) as fixture (user_id, email);

insert into public.restaurants (
  id, user_id, name, login_email, area_id, location, status
)
values
  (
    'f0610000-0000-0000-0000-0000000000a1',
    'f0610000-0000-0000-0000-000000000001',
    'Olive Grove Bakery',
    'near@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3700, 24.4510), 4326)::extensions.geography,
    'active'
  ),
  (
    'f0610000-0000-0000-0000-0000000000a2',
    'f0610000-0000-0000-0000-000000000002',
    'Saffron Table',
    'mid@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3700, 24.4700), 4326)::extensions.geography,
    'active'
  ),
  (
    'f0610000-0000-0000-0000-0000000000a3',
    'f0610000-0000-0000-0000-000000000003',
    'Far Kitchen',
    'far@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3700, 25.0000), 4326)::extensions.geography,
    'active'
  ),
  (
    'f0610000-0000-0000-0000-0000000000a4',
    'f0610000-0000-0000-0000-000000000004',
    'Paused Place',
    'paused@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3701, 24.4510), 4326)::extensions.geography,
    'suspended'
  ),
  (
    'f0610000-0000-0000-0000-0000000000a5',
    'f0610000-0000-0000-0000-000000000005',
    'Closed Cafe',
    'closed@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3702, 24.4510), 4326)::extensions.geography,
    'active'
  ),
  (
    'f0610000-0000-0000-0000-0000000000a6',
    'f0610000-0000-0000-0000-000000000006',
    'Draft Deli',
    'draft@example.com',
    1,
    extensions.st_setsrid(extensions.st_makepoint(54.3703, 24.4510), 4326)::extensions.geography,
    'active'
  );

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
select restaurants.id, hours.weekday, '10:00', '22:00', restaurants.id = 'f0610000-0000-0000-0000-0000000000a5'
from public.restaurants
cross join generate_series(0, 6) as hours (weekday)
where restaurants.id::text like 'f0610000-0000-0000-0000-0000000000a%';

insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
select
  restaurants.id,
  '2026-11-23',
  '2026-11-23 12:00:00+00',
  '2026-11-23 17:00:00+00'
from public.restaurants
where restaurants.id::text like 'f0610000-0000-0000-0000-0000000000a%';

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, quantity_reserved, status
) values
  (
    'f0610000-0000-0000-0000-0000000000b1',
    'f0610000-0000-0000-0000-0000000000a1', '2026-11-23',
    'Garden salad', 1, 20, 10, 4, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b2',
    'f0610000-0000-0000-0000-0000000000a1', '2026-11-23',
    'Nut loaf', 6, 16, 8, 3, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b3',
    'f0610000-0000-0000-0000-0000000000a2', '2026-11-23',
    'Lentil bowl', 2, 30, 15, 2, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b4',
    'f0610000-0000-0000-0000-0000000000a3', '2026-11-23',
    'Far salad', 1, 20, 10, 1, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b5',
    'f0610000-0000-0000-0000-0000000000a4', '2026-11-23',
    'Paused salad', 1, 20, 10, 1, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b6',
    'f0610000-0000-0000-0000-0000000000a5', '2026-11-23',
    'Closed salad', 1, 20, 10, 1, 0, 'live'
  ),
  (
    'f0610000-0000-0000-0000-0000000000b7',
    'f0610000-0000-0000-0000-0000000000a6', '2026-11-23',
    'Draft salad', 1, 20, 10, 1, 0, 'draft'
  );

insert into public.listing_tags (listing_id, tag_id)
values
  ('f0610000-0000-0000-0000-0000000000b1', 1),
  ('f0610000-0000-0000-0000-0000000000b2', 2),
  ('f0610000-0000-0000-0000-0000000000b2', 4),
  ('f0610000-0000-0000-0000-0000000000b3', 1);

select is(
  (
    select count(*)
    from public.nearby_restaurants(24.45, 54.37)
  )::int,
  2,
  'default radius keeps open restaurants and drops far, paused, closed, and draft-only'
);

select is(
  (
    select id::text
    from public.nearby_restaurants(24.45, 54.37)
    limit 1
  ),
  'f0610000-0000-0000-0000-0000000000a1',
  'the nearest restaurant is first'
);

select is(
  (
    select count(*)::int = 1
      and bool_and(items_left = 7)
      and bool_and(min_price = 8)
    from public.nearby_restaurants(24.45, 54.37)
    where id = 'f0610000-0000-0000-0000-0000000000a1'
  ),
  true,
  'items left and the lowest price count every visible listing'
);

select is(
  (
    select id::text
    from public.nearby_restaurants(24.45, 54.37, 500)
  ),
  'f0610000-0000-0000-0000-0000000000a1',
  'a short radius drops the restaurant further away'
);

select is(
  (
    select id::text
    from public.nearby_restaurants(24.45, 54.37, null, 1::smallint)
  ),
  'f0610000-0000-0000-0000-0000000000a1',
  'a category keeps only restaurants with a visible listing in it'
);

select is(
  (
    select items_left
    from public.nearby_restaurants(24.45, 54.37, null, 1::smallint)
    where id = 'f0610000-0000-0000-0000-0000000000a1'
  ),
  4,
  'the category filter counts only matching listings'
);

select is(
  (
    select string_agg(id::text, ',' order by distance_m)
    from public.nearby_restaurants(24.45, 54.37, null, null, array[1]::smallint[])
  ),
  'f0610000-0000-0000-0000-0000000000a1,f0610000-0000-0000-0000-0000000000a2',
  'dietary tags match any selected tag'
);

select is(
  (
    select items_left
    from public.nearby_restaurants(24.45, 54.37, null, null, array[4]::smallint[])
    where id = 'f0610000-0000-0000-0000-0000000000a1'
  ),
  4,
  'the Contains nuts id hides nut items'
);

select is(
  (
    select count(*)
    from public.nearby_restaurants(
      24.45, 54.37, null, null, array[2, 4]::smallint[]
    )
  )::int,
  0,
  'a tag and No nuts together exclude a nut item that has the tag'
);

select is(
  (
    select id::text
    from public.nearby_restaurants(24.45, 54.37, null, null, null, 'SAFFRON')
  ),
  'f0610000-0000-0000-0000-0000000000a2',
  'name search is a case-insensitive substring'
);

select is(
  (
    select count(*)
    from public.nearby_restaurants(24.45, 54.37, null, 6::smallint, null, 'saffron')
  )::int,
  0,
  'search and category apply together'
);

select ok(
  has_function_privilege(
    'anon',
    'public.nearby_restaurants(double precision, double precision, double precision, smallint, smallint[], text)',
    'execute'
  ),
  'a guest can call nearby_restaurants'
);

select ok(
  has_function_privilege(
    'authenticated',
    'public.nearby_restaurants(double precision, double precision, double precision, smallint, smallint[], text)',
    'execute'
  ),
  'a signed-in user can call nearby_restaurants'
);

select ok(
  not has_function_privilege(
    'public',
    'public.nearby_restaurants(double precision, double precision, double precision, smallint, smallint[], text)',
    'execute'
  ),
  'public does not keep execute'
);

-- Two hundred restaurants around a separate origin, for the timing check.
do $$
declare
  i int;
  password text := extensions.crypt('test-password', extensions.gen_salt('bf'));
  uid uuid;
  rid uuid;
  lid uuid;
begin
  for i in 1..200 loop
    uid := format('f0611000-0000-4000-8000-%s', lpad(i::text, 12, '0'))::uuid;
    rid := format('f0612000-0000-4000-8000-%s', lpad(i::text, 12, '0'))::uuid;
    lid := format('f0613000-0000-4000-8000-%s', lpad(i::text, 12, '0'))::uuid;

    insert into auth.users (
      instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
      raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
      confirmation_token, email_change, email_change_token_new,
      email_change_token_current, recovery_token
    ) values (
      '00000000-0000-0000-0000-000000000000',
      uid, 'authenticated', 'authenticated',
      'load-' || i || '@example.com',
      password, now(),
      '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb,
      now(), now(), '', '', '', '', ''
    );

    insert into public.restaurants (
      id, user_id, name, login_email, area_id, location, status
    ) values (
      rid, uid, 'Load ' || i, 'load-' || i || '@example.com', 1,
      extensions.st_setsrid(
        extensions.st_makepoint(
          54.0 + ((i - 1) / 20) * 0.002,
          24.0 + ((i - 1) % 20) * 0.002
        ),
        4326
      )::extensions.geography,
      'active'
    );

    insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
    values (rid, 1, '00:00', '23:59', false);

    insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
    values (rid, '2026-11-23', '2026-11-23 12:00:00+00', '2026-11-23 17:00:00+00');

    insert into public.listings (
      id, restaurant_id, date, name, category_id, original_price, discounted_price,
      quantity, status
    ) values (
      lid, rid, '2026-11-23', 'Surplus ' || i, 1, 20, 10, 2, 'live'
    );
  end loop;
end $$;

analyze public.restaurants;
analyze public.listings;
analyze public.pickup_windows;

do $$
declare
  raw text;
  elapsed numeric;
  rows int;
begin
  execute $explain$
    explain (analyze, format json)
    select * from public.nearby_restaurants(24.0, 54.0)
  $explain$
  into raw;
  elapsed := (raw::jsonb -> 0 ->> 'Execution Time')::numeric;
  rows := (raw::jsonb -> 0 -> 'Plan' ->> 'Actual Rows')::int;
  perform set_config('app.nearby_ms', elapsed::text, true);
  perform set_config('app.nearby_rows', rows::text, true);
end $$;

select ok(
  current_setting('app.nearby_rows')::int = 200
    and current_setting('app.nearby_ms')::numeric < 200,
  'two hundred restaurants return in under 200 ms'
);

select * from finish();
rollback;
