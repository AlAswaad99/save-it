-- T10.5. A pickup reminder is queued once, and only inside the reminder window.

begin;
select plan(10);

select ok(
  not has_function_privilege('anon', 'public.send_reminders()', 'execute'),
  'anon cannot send reminders'
);
select ok(
  not has_function_privilege('authenticated', 'public.send_reminders()', 'execute'),
  'a signed-in user cannot send reminders'
);
select ok(
  exists (
    select 1 from cron.job
    where jobname = 'send_reminders'
      and schedule = '*/5 * * * *'
  ),
  'send_reminders runs every five minutes'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values
  (
    '00000000-0000-0000-0000-000000000000',
    'f1100000-0000-0000-0000-000000000001',
    'authenticated', 'authenticated', 'sara.remind@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f1100000-0000-0000-0000-000000000002',
    'authenticated', 'authenticated', 'olive.remind@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'f1100000-0000-0000-0000-000000000003',
    'authenticated', 'authenticated', 'late.remind@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
    '', '', '', '', ''
  );

update public.profiles
set role = 'restaurant'
where id in (
  'f1100000-0000-0000-0000-000000000002',
  'f1100000-0000-0000-0000-000000000003'
);

insert into public.restaurants (id, user_id, name, login_email, area_id)
values
  (
    'f1100000-0000-0000-0000-0000000000b1',
    'f1100000-0000-0000-0000-000000000002',
    'Olive Grove Bakery',
    'olive.remind@example.com',
    1
  ),
  (
    'f1100000-0000-0000-0000-0000000000b2',
    'f1100000-0000-0000-0000-000000000003',
    'Late Kitchen',
    'late.remind@example.com',
    2
  );

insert into public.pickup_windows (id, restaurant_id, date, starts_at, ends_at)
values
  (
    'f1100000-0000-0000-0000-0000000000a1',
    'f1100000-0000-0000-0000-0000000000b1',
    date '2026-10-29',
    '2026-10-29 16:00:00+04',
    '2026-10-29 16:20:00+04'
  ),
  (
    'f1100000-0000-0000-0000-0000000000a2',
    'f1100000-0000-0000-0000-0000000000b2',
    date '2026-10-29',
    '2026-10-29 16:00:00+04',
    '2026-10-29 21:00:00+04'
  );

insert into public.orders (
  id, code, customer_id, customer_name, restaurant_id, pickup_window_id,
  status, total, commission_rate, commission_amount
)
values
  (
    'f1100000-0000-0000-0000-0000000000e1',
    'K7Q2MX',
    'f1100000-0000-0000-0000-000000000001',
    'Sara',
    'f1100000-0000-0000-0000-0000000000b1',
    'f1100000-0000-0000-0000-0000000000a1',
    'reserved', 20.00, 0.4000, 8.00
  ),
  (
    'f1100000-0000-0000-0000-0000000000e2',
    'P2C8NV',
    'f1100000-0000-0000-0000-000000000001',
    'Sara',
    'f1100000-0000-0000-0000-0000000000b1',
    'f1100000-0000-0000-0000-0000000000a1',
    'collected', 15.00, 0.4000, 6.00
  ),
  (
    'f1100000-0000-0000-0000-0000000000e3',
    'H2D5LP',
    'f1100000-0000-0000-0000-000000000001',
    'Sara',
    'f1100000-0000-0000-0000-0000000000b2',
    'f1100000-0000-0000-0000-0000000000a2',
    'reserved', 18.00, 0.4000, 7.20
  );

select set_config('app.fake_now', '2026-10-29 12:00:00+00', true);

select is(public.send_reminders(), 1, 'the order inside the reminder window is queued');
select is(
  (
    select payload ->> 'route'
    from public.outbox
    where template = 'pickup_reminder'
  ),
  '/orders/f1100000-0000-0000-0000-0000000000e1',
  'the reminder opens the order'
);
select is(
  (
    select payload ->> 'restaurant'
    from public.outbox
    where template = 'pickup_reminder'
  ),
  'Olive Grove Bakery',
  'the reminder names the restaurant'
);
select ok(
  (
    select reminder_sent_at is not null
    from public.orders
    where id = 'f1100000-0000-0000-0000-0000000000e1'
  ),
  'the order is marked so the reminder is not sent again'
);
select is(public.send_reminders(), 0, 'a second run queues nothing');
select is(
  (select count(*) from public.outbox where template = 'pickup_reminder'),
  1::bigint,
  'the reminder row is still the only one'
);
select ok(
  (
    select reminder_sent_at is null
    from public.orders
    where id = 'f1100000-0000-0000-0000-0000000000e3'
  ),
  'an order outside the reminder window is left alone'
);

select * from finish();
rollback;
