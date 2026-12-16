-- T10.4. A claimed row is not claimed again. A failure retries until five attempts.

begin;
select plan(12);

select ok(
  not has_function_privilege('authenticated', 'public.claim_outbox(integer)', 'execute'),
  'a signed-in user cannot claim the outbox'
);
select ok(
  not has_function_privilege(
    'authenticated',
    'public.finish_outbox(uuid, boolean, text)',
    'execute'
  ),
  'a signed-in user cannot finish an outbox row'
);
select ok(
  not has_function_privilege('anon', 'public.dispatch_outbox()', 'execute'),
  'anon cannot call dispatch'
);
select ok(
  exists (
    select 1 from cron.job
    where jobname = 'dispatch_outbox'
      and schedule = '* * * * *'
  ),
  'dispatch_outbox runs every minute'
);

select lives_ok(
  $$select public.dispatch_outbox()$$,
  'dispatch does nothing until the vault secrets are set'
);

insert into auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, email_change, email_change_token_new,
  email_change_token_current, recovery_token
)
values (
  '00000000-0000-0000-0000-000000000000',
  'f10f0000-0000-0000-0000-000000000001',
  'authenticated', 'authenticated', 'dispatch@example.com',
  extensions.crypt('test-password', extensions.gen_salt('bf')), now(),
  '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(),
  '', '', '', '', ''
);

insert into public.outbox (id, channel, recipient_user_id, template, payload)
values
  (
    'f10f0000-0000-0000-0000-0000000000a1',
    'push',
    'f10f0000-0000-0000-0000-000000000001',
    'order_confirmed',
    '{"name":"Sara","route":"/orders/f10f"}'::jsonb
  ),
  (
    'f10f0000-0000-0000-0000-0000000000a2',
    'email',
    'f10f0000-0000-0000-0000-000000000001',
    'welcome',
    '{"name":"Sara"}'::jsonb
  );

select is(
  (public.claim_outbox(20) -> 0 ->> 'attempts')::integer,
  1,
  'the first claim counts an attempt'
);
select is(
  jsonb_array_length(public.claim_outbox(20)),
  0,
  'a leased row is not claimed again'
);

select public.finish_outbox('f10f0000-0000-0000-0000-0000000000a1', true, null);
select is(
  (select state::text from public.outbox where id = 'f10f0000-0000-0000-0000-0000000000a1'),
  'sent',
  'a successful send is marked sent'
);
select public.finish_outbox('f10f0000-0000-0000-0000-0000000000a1', false, 'again');
select is(
  (select state::text from public.outbox where id = 'f10f0000-0000-0000-0000-0000000000a1'),
  'sent',
  'finishing a sent row again does not reopen it'
);

update public.outbox
set next_attempt_at = now() - interval '1 minute'
where id = 'f10f0000-0000-0000-0000-0000000000a1';
select is(
  jsonb_array_length(public.claim_outbox(20)),
  0,
  'a sent row stays out of the queue'
);

select public.finish_outbox('f10f0000-0000-0000-0000-0000000000a2', false, 'resend down');
select is(
  (select state::text from public.outbox where id = 'f10f0000-0000-0000-0000-0000000000a2'),
  'pending',
  'a failed send stays pending for a retry'
);

update public.outbox
set attempts = 4, next_attempt_at = now() - interval '1 minute', state = 'pending'
where id = 'f10f0000-0000-0000-0000-0000000000a2';
select public.claim_outbox(20);
select public.finish_outbox('f10f0000-0000-0000-0000-0000000000a2', false, 'still down');
select is(
  (select state::text from public.outbox where id = 'f10f0000-0000-0000-0000-0000000000a2'),
  'failed',
  'the fifth failure stops the retries'
);

select * from finish();
rollback;
