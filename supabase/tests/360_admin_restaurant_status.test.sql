begin;
select plan(7);
insert into auth.users(id,email) values
 ('00000009-0000-4000-8000-000000000003','admin-95@example.org'),
 ('00000009-0000-4000-8000-000000000004','manager-95@example.org');
update public.profiles set role='admin' where email='admin-95@example.org';
update public.profiles set role='restaurant' where email='manager-95@example.org';
insert into public.restaurants(id,user_id,name,area_id,login_email)
values ('00000009-0000-4000-8000-000000000005','00000009-0000-4000-8000-000000000004',
  'Kitchen',1,'manager-95@example.org');
select ok(not has_column_privilege('authenticated','public.restaurants','status','UPDATE'),
  'direct edits cannot bypass audit');
select set_config('request.jwt.claims','{"sub":"00000009-0000-4000-8000-000000000004"}',true);
select throws_ok($$select public.admin_set_restaurant_status(public.my_restaurant_id(),'suspended')$$,
  'P0001','SI001','only admins can suspend');
select set_config('request.jwt.claims','{"sub":"00000009-0000-4000-8000-000000000003"}',true);
set local role authenticated;
select public.admin_set_restaurant_status('00000009-0000-4000-8000-000000000005','suspended');
select ok(not public.restaurant_is_active('00000009-0000-4000-8000-000000000005'),'suspended');
select is((select count(*) from public.audit_log where action='set_restaurant_status' and detail->>'status'='suspended'
  and target_id='00000009-0000-4000-8000-000000000005' and actor_id=auth.uid()),1::bigint,'one audit entry');
select public.admin_set_restaurant_status('00000009-0000-4000-8000-000000000005','active');
select ok(public.restaurant_is_active('00000009-0000-4000-8000-000000000005'),'active again');
select is((select count(*) from public.audit_log where action='set_restaurant_status'
  and target_id='00000009-0000-4000-8000-000000000005' and detail->>'status'='active'),1::bigint,'lift audited');
reset role;
update public.profiles set is_active=false where email='admin-95@example.org';
select throws_ok($$select public.admin_set_restaurant_status('00000009-0000-4000-8000-000000000005','suspended')$$,
  'P0001','SI001','deactivated admin rejected');
select * from finish();
rollback;
