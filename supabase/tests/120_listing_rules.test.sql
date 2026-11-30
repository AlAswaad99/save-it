begin;
select plan(3);

select ok(
  not has_function_privilege('anon', 'public.listing_rules()', 'execute'),
  'anon cannot read listing rules'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0530000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-rules@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0530000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location)
values (
  'f0530000-0000-0000-0000-0000000000b1',
  'f0530000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-rules@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0530000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);
select set_config('app.fake_now', '2026-11-23 10:00:00+00', true);

select is(
  (public.listing_rules() ->> 'min_discount')::numeric,
  0.50,
  'the minimum discount comes from app_settings'
);
select is(
  (public.listing_rules() ->> 'date')::date,
  date '2026-11-23',
  'the listing date is today in Asia/Dubai'
);

select * from finish();
rollback;
