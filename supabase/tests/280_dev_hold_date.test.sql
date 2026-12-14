begin;
select plan(6);

select is(
  public.setting('dev_hold_date'),
  'null'::jsonb,
  'the hold starts off'
);

select ok(
  public.dev_held_now() is null,
  'an empty hold does not move the clock'
);

update public.app_settings
set value = '"2026-11-23"'::jsonb
where key = 'dev_hold_date';

select set_config('app.fake_now', '2026-11-20 10:00:00+00', true);

select is(
  public.app_now(),
  '2026-11-20 10:00:00+00'::timestamptz,
  'a test clock ignores the held date'
);

select set_config('app.fake_now', '', true);

select is(
  (public.app_now() at time zone 'Asia/Dubai')::date,
  '2026-11-23'::date,
  'the business date stays on the held date'
);

select ok(
  abs(
    extract(epoch from (
      (public.app_now() at time zone 'Asia/Dubai')::time
      - (now() at time zone 'Asia/Dubai')::time
    ))
  ) < 2,
  'the time of day stays the real Dubai time'
);

update public.app_settings
set value = 'null'::jsonb
where key = 'dev_hold_date';

select ok(
  public.dev_held_now() is null,
  'clearing the hold leaves the clock alone'
);

select * from finish();
rollback;
