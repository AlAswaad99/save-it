begin;
select plan(9);

create or replace function public.suspended_exec(p_uid uuid, p_sql text)
returns text
language plpgsql
set search_path = public
as $$
declare
  out text;
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', p_uid, 'role', 'authenticated')::text,
    true
  );
  execute 'set local role authenticated';
  begin
    execute p_sql into out;
  exception
    when others then
      out := sqlerrm;
  end;
  reset role;
  return out;
end;
$$;

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f0580000-0000-0000-0000-000000000002',
  'authenticated', 'authenticated', 'kitchen-paused@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

update public.profiles
set role = 'restaurant'
where id = 'f0580000-0000-0000-0000-000000000002';

insert into public.restaurants (id, user_id, name, login_email, area_id, location, status)
values (
  'f0580000-0000-0000-0000-0000000000b1',
  'f0580000-0000-0000-0000-000000000002',
  'Olive Grove Bakery',
  'kitchen-paused@example.com',
  1,
  extensions.st_setsrid(extensions.st_makepoint(54.37, 24.45), 4326)::extensions.geography,
  'active'
);

insert into public.opening_hours (restaurant_id, weekday, opens_at, closes_at, is_closed)
values ('f0580000-0000-0000-0000-0000000000b1', 1, '10:00', '22:00', false);

select set_config('app.fake_now', '2026-11-23 12:00:00+00', true);
select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'f0580000-0000-0000-0000-000000000002',
    'role', 'authenticated'
  )::text,
  true
);

select public.set_pickup_window('16:00', '21:00');

insert into public.listings (
  id, restaurant_id, date, name, category_id, original_price, discounted_price,
  quantity, status
) values (
  'f0580000-0000-0000-0000-0000000000c1',
  'f0580000-0000-0000-0000-0000000000b1', '2026-11-23',
  'Croissant box', 6, 40, 15, 6, 'live'
);

insert into public.orders (
  id, code, customer_name, restaurant_id, pickup_window_id,
  total, commission_rate, commission_amount
) values (
  'f0580000-0000-0000-0000-0000000000d1',
  'ABC234',
  'Ada',
  'f0580000-0000-0000-0000-0000000000b1',
  (select id from public.pickup_windows where date = '2026-11-23'),
  15, 0.4000, 6
);

update public.restaurants
set status = 'suspended'
where id = 'f0580000-0000-0000-0000-0000000000b1';

select is(
  public.suspended_exec(
    'f0580000-0000-0000-0000-000000000002',
    $$
      with written as (
        insert into public.listings (
          restaurant_id, date, name, category_id, original_price, discounted_price, quantity
        ) values (
          'f0580000-0000-0000-0000-0000000000b1', '2026-11-23',
          'New box', 6, 40, 15, 4
        )
        returning 1
      )
      select count(*)::text from written
    $$
  ),
  'SI013',
  'a paused restaurant cannot insert a listing'
);
select is(
  public.suspended_exec(
    'f0580000-0000-0000-0000-000000000002',
    $$
      with written as (
        update public.listings
        set name = 'Renamed'
        where id = 'f0580000-0000-0000-0000-0000000000c1'
        returning 1
      )
      select count(*)::text from written
    $$
  ),
  'SI013',
  'a paused restaurant cannot update a listing'
);
select is(
  public.suspended_exec(
    'f0580000-0000-0000-0000-000000000002',
    $$
      with written as (
        insert into public.listing_tags (listing_id, tag_id)
        values ('f0580000-0000-0000-0000-0000000000c1', 1)
        returning 1
      )
      select count(*)::text from written
    $$
  ),
  'SI013',
  'a paused restaurant cannot change listing tags'
);
select throws_ok(
  $$select public.publish_listings(array['f0580000-0000-0000-0000-0000000000c1']::uuid[])$$,
  'P0001',
  'SI013',
  'a paused restaurant cannot publish'
);
select throws_ok(
  $$select public.remove_listing('f0580000-0000-0000-0000-0000000000c1')$$,
  'P0001',
  'SI013',
  'a paused restaurant cannot remove a listing'
);
select throws_ok(
  $$select public.copy_yesterday_listings()$$,
  'P0001',
  'SI013',
  'a paused restaurant cannot copy yesterday'
);
select is(
  public.suspended_exec(
    'f0580000-0000-0000-0000-000000000002',
    $$select count(*)::text from public.orders$$
  ),
  '1',
  'existing orders stay readable'
);
select is(
  public.today_summary() ->> 'status',
  'suspended',
  'the summary reports the paused status'
);
select is(
  public.today_summary() ->> 'support_email',
  public.setting('support_email') #>> '{}',
  'the summary email comes from settings'
);

select * from finish();
rollback;
