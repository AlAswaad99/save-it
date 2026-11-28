begin;
select plan(13);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0570000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-visible@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0570000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location, status)
values (
  'f0570000-0000-0000-0000-0000000000b1',
  'f0570000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-visible@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography,
  'active'
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0570000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0570000-0000-0000-0000-000000000002',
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
    'f0570000-0000-0000-0000-0000000000c1',
    'f0570000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Croissant box', 6, 40, 15, 6, 1, 'live'
  ),
  (
    'f0570000-0000-0000-0000-0000000000c2',
    'f0570000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Fruit tart', 6, 35, 14, 5, 0, 'draft'
  ),
  (
    'f0570000-0000-0000-0000-0000000000c3',
    'f0570000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Cinnamon rolls', 6, 25, 10, 2, 2, 'live'
  ),
  (
    'f0570000-0000-0000-0000-0000000000c4',
    'f0570000-0000-0000-0000-0000000000b1', '2026-11-23',
    'Old loaf', 6, 20, 8, 3, 0, 'removed'
  );

alter table public.listings disable trigger listings_validate;
insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, status
) values (
  'f0570000-0000-0000-0000-0000000000c5',
  'f0570000-0000-0000-0000-0000000000b1', '2026-11-22',
  'Yesterday', 6, 40, 15, 4, 'live'
);
alter table public.listings enable trigger listings_validate;

select is(
  public.restaurant_is_active('f0570000-0000-0000-0000-0000000000b1'),
  true,
  'an active restaurant is active'
);
select is(
  public.listing_is_visible(listings),
  true,
  'a live listing with stock, an open window, and an open restaurant is visible'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c1';

select is(
  public.listing_is_visible(listings),
  false,
  'a draft is not visible'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c2';

select is(
  public.listing_is_visible(listings),
  false,
  'a listing with nothing left is not visible'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c3';

select is(
  public.listing_is_visible(listings),
  false,
  'a removed listing is not visible'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c4';

select is(
  public.listing_is_visible(listings),
  false,
  'a listing from another day is not visible'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c5';

update public.pickup_windows
set ends_at = '2026-11-23 12:30:00+00'
where restaurant_id = 'f0570000-0000-0000-0000-0000000000b1';
select set_config('app.fake_now', '2026-11-23 13:00:00+00', true);

select is(
  public.listing_is_visible(listings),
  false,
  'a listing is hidden once the pickup window has ended'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c1';

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select public.set_pickup_window('16:00', '21:00');
delete from public.pickup_windows
where restaurant_id = 'f0570000-0000-0000-0000-0000000000b1';

select is(
  public.listing_is_visible(listings),
  false,
  'a listing is hidden when today has no pickup window'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c1';

select public.set_pickup_window('16:00', '21:00');
select set_config('app.fake_now', '2026-11-23 05:00:00+00', true);

select is(
  public.listing_is_visible(listings),
  false,
  'a listing is hidden while the restaurant is closed'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c1';

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
update public.restaurants
set status = 'suspended'
where id = 'f0570000-0000-0000-0000-0000000000b1';

select is(
  public.restaurant_is_active('f0570000-0000-0000-0000-0000000000b1'),
  false,
  'a suspended restaurant is not active'
);
select is(
  public.listing_is_visible(listings),
  false,
  'a listing is hidden while the restaurant is suspended'
)
from public.listings
where id = 'f0570000-0000-0000-0000-0000000000c1';

select ok(
  not has_function_privilege(
    'anon',
    'public.listing_is_visible(public.listings)',
    'execute'
  ),
  'anon cannot evaluate listing visibility'
);
select ok(
  not has_function_privilege(
    'anon',
    'public.restaurant_is_active(uuid)',
    'execute'
  ),
  'anon cannot read whether a restaurant is active'
);

select * from finish();
rollback;
