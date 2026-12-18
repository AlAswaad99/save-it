begin;
select plan(11);
insert into auth.users(id,email) values ('00000009-0000-4000-8000-000000000001','admin-94@example.org');
update public.profiles set role='admin' where id='00000009-0000-4000-8000-000000000001';

create function pg_temp.setup_form() returns jsonb language sql as $$
  select jsonb_build_object(
    'name','Kitchen','phone','+971501234567','logo_path','test.png','area_id',1,
    'place','{"id":"abc","formattedAddress":"Abu Dhabi","location":{"latitude":24,"longitude":54}}'::jsonb,
    'hours',(select jsonb_agg(jsonb_build_object(
      'is_closed',d=1,'opens_at','18:00','closes_at','02:00') order by d)
      from generate_series(0,6) d)
  );
$$;
create function pg_temp.register(form jsonb) returns void language sql as $$
  insert into auth.users(id,email) values (
    '00000009-0000-4000-8000-000000000002','manager-94@example.org');
  update auth.users set raw_app_meta_data =
    jsonb_build_object('role','restaurant','user_role','restaurant',
      'created_by','00000009-0000-4000-8000-000000000001','restaurant_setup',form)
  where id='00000009-0000-4000-8000-000000000002';
$$;
select throws_ok($$select pg_temp.register(pg_temp.setup_form() - 'hours')$$,
  'P0001','Invalid restaurant','incomplete hours reject registration');
select is((select count(*) from auth.users where email='manager-94@example.org'),0::bigint,'no orphan login');
select pg_temp.register(pg_temp.setup_form());
select ok((select not (raw_app_meta_data ? 'restaurant_setup') from auth.users
  where email='manager-94@example.org'),'JWT metadata cleared');
select set_config('request.jwt.claims','{"sub":"00000009-0000-4000-8000-000000000002"}',true);
select is(public.app_role()::text,'restaurant','Business profile ready');
select ok(public.my_restaurant_id() is not null,'Business login resolves restaurant');
select is((select count(*) from public.opening_hours where restaurant_id=public.my_restaurant_id()),
  7::bigint,'seven days');
select ok((select is_closed and opens_at is null from public.opening_hours
  where restaurant_id=public.my_restaurant_id() and weekday=1),'Monday closed');
select throws_ok($$select public.admin_edit_restaurant(public.my_restaurant_id(),'{}')$$,
  'P0001','SI001','restaurant cannot edit itself');
select set_config('request.jwt.claims','{"sub":"00000009-0000-4000-8000-000000000001"}',true);
select public.admin_edit_restaurant(id,(pg_temp.setup_form() - 'place') || '{"name":"Edited"}'::jsonb)
  from public.restaurants where login_email='manager-94@example.org';
select is((select name from public.restaurants where login_email='manager-94@example.org'),'Edited','edit saved');
select is((select public.address_pin(r)->'coordinates' from public.restaurants r
  where login_email='manager-94@example.org'),'[54,24]'::jsonb,'edit form receives longitude and latitude');
select ok((select place_id='abc' and extensions.st_x(location::extensions.geometry)=54
  from public.restaurants where login_email='manager-94@example.org'),'pin preserved');
select * from finish();
rollback;
