-- T05.3. Opening hours and pickup bounds for the window screen (BM-02).
-- The restaurant cannot read app_settings directly.

create or replace function public.pickup_window_context()
returns jsonb
language plpgsql
stable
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
  window_row public.pickup_windows;
  start_label text;
  end_label text;
begin
  if caller is null or public.app_role() is distinct from 'restaurant' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  restaurant := public.my_restaurant_id();
  if restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  today := public.app_today();

  select opening_hours.opens_at, opening_hours.closes_at, opening_hours.is_closed
  into open_at, close_at, closed
  from public.opening_hours
  where opening_hours.restaurant_id = restaurant
    and opening_hours.weekday = extract(dow from today)::int;

  if not found then
    closed := true;
  end if;

  select *
  into window_row
  from public.pickup_windows
  where pickup_windows.restaurant_id = restaurant
    and pickup_windows.date = today;

  if found then
    start_label := to_char(window_row.starts_at at time zone 'Asia/Dubai', 'HH24:MI');
    end_label := to_char(window_row.ends_at at time zone 'Asia/Dubai', 'HH24:MI');
  end if;

  return jsonb_build_object(
    'date', today,
    'opens', to_char(open_at, 'HH24:MI'),
    'closes', to_char(close_at, 'HH24:MI'),
    'is_closed', coalesce(closed, true),
    'earliest', public.setting('pickup_earliest') #>> '{}',
    'latest', public.setting('pickup_latest') #>> '{}',
    'starts_at', start_label,
    'ends_at', end_label
  );
end;
$$;

comment on function public.pickup_window_context() is
  'Today''s opening hours, pickup bounds from app_settings, and the current window.';

revoke all on function public.pickup_window_context() from public, anon;
grant execute on function public.pickup_window_context() to authenticated;
