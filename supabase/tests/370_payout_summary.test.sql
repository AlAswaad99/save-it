begin;
select plan(17);
select ok(not has_function_privilege('anon','public.payout_summary(date,uuid)','execute'),'anonymous denied');

insert into auth.users (id,email) values
 ('11000000-0000-4000-8000-000000000001','first.payout@example.org'),
 ('11000000-0000-4000-8000-000000000002','other.payout@example.org'),
 ('11000000-0000-4000-8000-000000000003','admin.payout@example.org'),
 ('11000000-0000-4000-8000-000000000004','customer.payout@example.org');
update public.profiles set role='restaurant' where email in ('first.payout@example.org','other.payout@example.org');
update public.profiles set role='admin' where email='admin.payout@example.org';
insert into public.restaurants (id,user_id,name,area_id,login_email)
select id, id, 'Test Kitchen', 1, email from public.profiles
where email in ('first.payout@example.org','other.payout@example.org');
insert into public.pickup_windows(id,restaurant_id,date,starts_at,ends_at)
select id,id,'2026-12-01','2026-12-01 17:00+04','2026-12-01 21:00+04' from public.restaurants
where login_email in ('first.payout@example.org','other.payout@example.org');

insert into public.orders(code,restaurant_id,pickup_window_id,customer_name,status,
  reserved_at,collected_at,total,commission_rate,commission_amount)
select code,r.id,r.id,'Guest',state::public.order_status,
  '2026-11-30 19:30+00',at_time::timestamptz,total,rate,round(total*rate,2)
from (values
  ('AAAA22','collected','2026-11-30 19:59:59+00',70,0.10),
  ('BBBB22','collected','2026-11-30 20:00:00+00',10.04,0.10),
  ('CCCC22','collected','2026-12-31 19:59:59.999+00',11.02,0.20),
  ('DDDD22','collected','2026-12-31 20:00:00+00',80,0.10),
  ('EEEE22','reserved','2026-12-15 10:00+00',10,0.10),
  ('FFFF22','expired','2026-12-15 10:00+00',20,0.10),
  ('GGGG22','cancelled','2026-12-15 10:00+00',30,0.10),
  ('HHHH22','collected','2026-12-15 10:00+00',90,0.10)
) as fixture(code,state,at_time,total,rate)
join public.restaurants r on r.login_email = case when code='HHHH22'
  then 'other.payout@example.org' else 'first.payout@example.org' end;

set local role authenticated;
select set_config('request.jwt.claims','{"sub":"11000000-0000-4000-8000-000000000001"}',true);
create temporary table report as select public.payout_summary('2026-12-15') as p;
select is(p->>'month','2026-12','month normalized') from report;
select is(p->>'orders','2','only collected orders in this Dubai month') from report;
select is(p->>'sales','21.06','sale totals') from report;
-- 1.004 + 2.204 = 3.208. Rounding per order would incorrectly give 3.20.
select is(p->>'commission','3.21','two different rates rounded once') from report;
select is(p->>'due','17.85','sales less monthly commission') from report;
select is(p#>>'{rows,0,collected_at}','2026-12-01 00:00:00','Dubai midnight included') from report;
select is(p#>>'{rows,1,code}','CCCC22','last instant included') from report;
select is(jsonb_array_length(p->'rows'),2,'no extra rows') from report;
select is(p#>'{rows,0}', '{"code":"BBBB22","collected_at":"2026-12-01 00:00:00","total":"10.04"}'::jsonb,
  'sale only without customer or per-order commission') from report;
select is(public.payout_summary('2027-01-01')->>'sales','80.00','next midnight starts new year');
select ok(public.payout_summary('2027-02-01') @>
  '{"orders":0,"sales":"0.00","commission":"0.00","due":"0.00","rows":[]}'::jsonb,'empty month');
select throws_ok($$select public.payout_summary('2026-12-01','11000000-0000-4000-8000-000000000002')$$,
  'P0001','SI001','other restaurant denied');
select set_config('request.jwt.claims','{"sub":"11000000-0000-4000-8000-000000000004"}',true);
select throws_ok($$select public.payout_summary('2026-12-01')$$,'P0001','SI001','customer denied');
select set_config('request.jwt.claims','{"sub":"11000000-0000-4000-8000-000000000003"}',true);
select throws_ok($$select public.payout_summary('2026-12-01')$$,'P0001','SI001','admin must select restaurant');
select is(public.payout_summary('2026-12-01','11000000-0000-4000-8000-000000000002')->>'sales',
  '90.00','admin gets only requested restaurant');
reset role;
update public.profiles set is_active=false where email='admin.payout@example.org';
select throws_ok($$select public.payout_summary('2026-12-01','11000000-0000-4000-8000-000000000002')$$,
  'P0001','SI001','disabled admin denied');
select * from finish();
rollback;
