-- T10.5. Queue pickup_reminder once, reminder_minutes before the window ends.
-- reserve_order, cancel_order, expire_orders, and complete_profile already queue
-- their outbox rows in the same transaction as the change.

create or replace function public.send_reminders()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  queued_count integer;
  minutes integer;
begin
  minutes := (public.setting('reminder_minutes') #>> '{}')::integer;
  if minutes is null then
    return 0;
  end if;

  with due as (
    select
      orders.id,
      orders.customer_id,
      restaurants.name as restaurant_name,
      pickup_windows.ends_at
    from public.orders
    join public.pickup_windows
      on pickup_windows.id = orders.pickup_window_id
    join public.restaurants
      on restaurants.id = orders.restaurant_id
    where orders.status = 'reserved'
      and orders.reminder_sent_at is null
      and orders.customer_id is not null
      and pickup_windows.ends_at > public.app_now()
      and pickup_windows.ends_at <= public.app_now() + make_interval(mins => minutes)
    for update of orders skip locked
  ),
  marked as (
    update public.orders
    set reminder_sent_at = public.app_now()
    from due
    where orders.id = due.id
    returning orders.id
  ),
  queued as (
    insert into public.outbox (channel, recipient_user_id, template, payload)
    select
      'push',
      due.customer_id,
      'pickup_reminder',
      jsonb_build_object(
        'restaurant', due.restaurant_name,
        'end', due.ends_at,
        'order_id', due.id,
        'route', '/orders/' || due.id::text
      )
    from due
    join marked on marked.id = due.id
    returning 1
  )
  select count(*)::integer
  into queued_count
  from queued;

  return coalesce(queued_count, 0);
end;
$$;

comment on function public.send_reminders() is
  'Queue one pickup_reminder for each reserved order inside reminder_minutes of the window end.';

revoke all on function public.send_reminders() from public, anon, authenticated;

select cron.schedule(
  'send_reminders',
  '*/5 * * * *',
  $$select public.send_reminders()$$
);
