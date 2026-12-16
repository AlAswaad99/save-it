begin;
select plan(28);

insert into auth.users (
  instance_id,
  id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data,
  created_at,
  updated_at,
  confirmation_token,
  email_change,
  email_change_token_new,
  email_change_token_current,
  recovery_token
)
values
  (
    '00000000-0000-0000-0000-000000000000',
    'a0910000-0000-4000-8000-000000000001',
    'authenticated',
    'authenticated',
    'admin.one@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"],"role":"admin","user_role":"admin"}'::jsonb,
    '{}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    '',
    ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'a0910000-0000-4000-8000-000000000002',
    'authenticated',
    'authenticated',
    'admin.two@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"],"role":"admin","user_role":"admin"}'::jsonb,
    '{}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    '',
    ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'a0910000-0000-4000-8000-000000000003',
    'authenticated',
    'authenticated',
    'customer.three@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"]}'::jsonb,
    '{}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    '',
    ''
  ),
  (
    '00000000-0000-0000-0000-000000000000',
    'a0910000-0000-4000-8000-000000000004',
    'authenticated',
    'authenticated',
    'admin.four@example.com',
    extensions.crypt('test-password', extensions.gen_salt('bf')),
    now(),
    '{"provider":"email","providers":["email"],"role":"admin","user_role":"admin"}'::jsonb,
    '{}'::jsonb,
    now(),
    now(),
    '',
    '',
    '',
    '',
    ''
  );

update public.profiles
set role = 'admin', full_name = 'Admin One', is_active = true
where id = 'a0910000-0000-4000-8000-000000000001';

update public.profiles
set role = 'admin', full_name = 'Admin Two', is_active = true
where id = 'a0910000-0000-4000-8000-000000000002';

select ok(
  not has_function_privilege('anon', 'public.admin_register_admin(uuid, text)', 'execute'),
  'anon cannot register an admin'
);
select ok(
  not has_function_privilege('anon', 'public.admin_deactivate_admin(uuid)', 'execute'),
  'anon cannot deactivate an admin'
);
select ok(
  not has_function_privilege('anon', 'public.admin_note_password_reset(uuid)', 'execute'),
  'anon cannot note a password reset'
);
select ok(
  has_function_privilege('authenticated', 'public.admin_register_admin(uuid, text)', 'execute'),
  'a signed-in user can call admin_register_admin'
);
select ok(
  has_function_privilege('authenticated', 'public.admin_deactivate_admin(uuid)', 'execute'),
  'a signed-in user can call admin_deactivate_admin'
);
select ok(
  has_function_privilege(
    'authenticated',
    'public.admin_note_password_reset(uuid)',
    'execute'
  ),
  'a signed-in user can call admin_note_password_reset'
);

select throws_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000002')$$,
  'P0001',
  'SI001',
  'a guest cannot deactivate an admin'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'a0910000-0000-4000-8000-000000000003',
    'role', 'authenticated',
    'user_role', 'customer'
  )::text,
  true
);
select throws_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000002')$$,
  'P0001',
  'SI001',
  'a customer cannot deactivate an admin'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'a0910000-0000-4000-8000-000000000001',
    'role', 'authenticated',
    'user_role', 'admin'
  )::text,
  true
);
select is(public.is_admin(), true, 'the acting admin is recognised');
select throws_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000001')$$,
  'P0001',
  'SI070',
  'an admin cannot deactivate themselves'
);
select throws_ok(
  $$select public.admin_note_password_reset('a0910000-0000-4000-8000-000000000001')$$,
  'P0001',
  'SI070',
  'an admin cannot reset their own password'
);
select throws_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000003')$$,
  'P0001',
  'SI001',
  'an admin cannot deactivate a customer'
);
select throws_ok(
  $$select public.admin_register_admin('a0910000-0000-4000-8000-000000000001', 'Self')$$,
  'P0001',
  'SI001',
  'an admin cannot register themselves'
);
select throws_ok(
  $$select public.admin_register_admin('a0910000-0000-4000-8000-000000000003', 'Customer')$$,
  'P0001',
  'SI001',
  'a customer auth user cannot be promoted'
);
select throws_ok(
  $$select public.admin_register_admin('a0910000-0000-4000-8000-000000000004', '   ')$$,
  'P0001',
  'SI001',
  'a new admin needs a name'
);

select lives_ok(
  $$select public.admin_note_password_reset('a0910000-0000-4000-8000-000000000002')$$,
  'an admin can note a reset for another active admin'
);
select is(
  (
    select count(*)
    from public.audit_log
    where action = 'reset_admin_password'
      and target_id = 'a0910000-0000-4000-8000-000000000002'
  ),
  1::bigint,
  'the password reset is written to the audit log'
);

select lives_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000002')$$,
  'an admin can deactivate another admin'
);
select is(
  (
    select is_active
    from public.profiles
    where id = 'a0910000-0000-4000-8000-000000000002'
  ),
  false,
  'the deactivated admin is inactive'
);
select is(
  (
    select count(*)
    from public.audit_log
    where action = 'deactivate_admin'
      and target_id = 'a0910000-0000-4000-8000-000000000002'
  ),
  1::bigint,
  'deactivation is written to the audit log'
);
select throws_ok(
  $$select public.admin_note_password_reset('a0910000-0000-4000-8000-000000000002')$$,
  'P0001',
  'SI001',
  'a deactivated admin cannot have their password reset'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'a0910000-0000-4000-8000-000000000002',
    'role', 'authenticated',
    'user_role', 'admin'
  )::text,
  true
);
select is(public.is_admin(), false, 'a deactivated admin is not an admin');
select throws_ok(
  $$select public.admin_deactivate_admin('a0910000-0000-4000-8000-000000000001')$$,
  'P0001',
  'SI001',
  'a deactivated admin cannot deactivate someone else'
);

select set_config(
  'request.jwt.claims',
  json_build_object(
    'sub', 'a0910000-0000-4000-8000-000000000001',
    'role', 'authenticated',
    'user_role', 'admin'
  )::text,
  true
);
select lives_ok(
  $$select public.admin_register_admin(
    'a0910000-0000-4000-8000-000000000004',
    'Noura Saeed'
  )$$,
  'an admin can register a new admin'
);
select is(
  (
    select role::text
    from public.profiles
    where id = 'a0910000-0000-4000-8000-000000000004'
  ),
  'admin',
  'the new profile is an admin'
);
select is(
  (
    select full_name
    from public.profiles
    where id = 'a0910000-0000-4000-8000-000000000004'
  ),
  'Noura Saeed',
  'the new admin keeps the name'
);
select is(
  (
    select email
    from public.profiles
    where id = 'a0910000-0000-4000-8000-000000000004'
  ),
  'admin.four@example.com',
  'the new admin keeps the login email'
);
select is(
  (
    select count(*)
    from public.audit_log
    where action = 'create_admin'
      and target_id = 'a0910000-0000-4000-8000-000000000004'
      and actor_id = 'a0910000-0000-4000-8000-000000000001'
  ),
  1::bigint,
  'creating an admin is written to the audit log'
);

select * from finish();
rollback;
