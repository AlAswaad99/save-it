-- T05.1. Today's pickup window (BM-02, SR-02).
-- Times are on app_today() in Asia/Dubai. Bounds come from opening_hours and app_settings.

create or replace function public.set_pickup_window(starts_at time, ends_at time)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  caller uuid := auth.uid();
  restaurant uuid;
  today date;
  open_at time;
  close_at time;
  closed boolean;
  earliest time;
  latest time;
  in_hours boolean;
  start_ts timestamptz;
  end_ts timestamptz;
  existing public.pickup_windows;
  order_count int;
  saved public.pickup_windows;
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public.my_restaurant_id();
  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  today := public.app_today();
  earliest := (public.setting('pickup_earliest') #>> '{}')::time;
  latest := (public.setting('pickup_latest') #>> '{}')::time;

  select opening_hours.opens_at, opening_hours.closes_at, opening_hours.is_closed
  into open_at, close_at, closed
  from public.opening_hours
  where opening_hours.restaurant_id = restaurant
    and opening_hours.weekday = extract(dow from today)::int;

  if ends_at <= starts_at then
    raise exception using errcode = 'P0001', message = 'SI011';
  end if;

  if found and not closed and close_at > open_at then
    in_hours := starts_at >= open_at and ends_at <= close_at;
  elsif found and not closed and close_at < open_at then
    -- Closes after midnight. A window still has to end on today.
    in_hours := starts_at >= open_at;
  else
    in_hours := false;
  end if;

  if not in_hours
    or starts_at < earliest
    or ends_at > latest
  then
    raise exception using
      errcode = 'P0001',
      message = 'SI010',
      detail = jsonb_build_object(
        'opens', to_char(open_at, 'HH24:MI'),
        'closes', to_char(close_at, 'HH24:MI'),
        'earliest', to_char(earliest, 'HH24:MI'),
        'latest', to_char(latest, 'HH24:MI')
      )::text;
  end if;

  start_ts := (today + starts_at) at time zone 'Asia/Dubai';
  end_ts := (today + ends_at) at time zone 'Asia/Dubai';

  select *
  into existing
  from public.pickup_windows
  where pickup_windows.restaurant_id = restaurant
    and pickup_windows.date = today;

  if found then
    select count(*)
    into order_count
    from public.orders
    where orders.pickup_window_id = existing.id;

    if order_count > 0 then
      if end_ts < existing.ends_at
        or (
          public.app_now() >= existing.starts_at
          and start_ts is distinct from existing.starts_at
        )
      then
        raise exception using errcode = 'P0001', message = 'SI012';
      end if;
    end if;

    update public.pickup_windows
    set starts_at = start_ts, ends_at = end_ts
    where pickup_windows.id = existing.id
    returning * into saved;
  else
    insert into public.pickup_windows (restaurant_id, date, starts_at, ends_at)
    values (restaurant, today, start_ts, end_ts)
    returning * into saved;
  end if;

  return jsonb_build_object(
    'id', saved.id,
    'restaurant_id', saved.restaurant_id,
    'date', saved.date,
    'starts_at', saved.starts_at,
    'ends_at', saved.ends_at
  );
end;
$$;

comment on function public.set_pickup_window(time, time) is
  'Sets today''s window inside opening hours and the pickup bounds. SI010–SI012.';

revoke all on function public.set_pickup_window(time, time) from public, anon;
grant execute on function public.set_pickup_window(time, time) to authenticated;
