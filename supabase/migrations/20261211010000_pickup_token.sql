-- Pickup QR secret and confirm_pickup (BM-09).
-- The six-character code stays for typing. The QR carries a separate 128-bit token.
-- Wrong codes for one restaurant pause after pickup_fail_limit.

-- The QR secret and the counter lock. Clients cannot read either table.
-- confirm_pickup accepts the typed code or saveit:v1:<token> (BM-09).

create table public.order_pickup_tokens (
  order_id uuid primary key references public.orders (id) on delete cascade,
  token_hash bytea not null,
  constraint order_pickup_tokens_hash_unique unique (token_hash)
);

comment on table public.order_pickup_tokens is
  'SHA-256 of the 16-byte QR secret. The plaintext is returned once by reserve_order.';

create table public.pickup_attempt_locks (
  restaurant_id uuid primary key references public.restaurants (id) on delete cascade,
  failures int not null default 0,
  locked_until timestamptz,
  constraint pickup_attempt_locks_failures check (failures >= 0)
);

comment on table public.pickup_attempt_locks is
  'Wrong pickup codes for one restaurant. A lock pauses the next attempt.';

alter table public.order_pickup_tokens enable row level security;
alter table public.pickup_attempt_locks enable row level security;

revoke all on public.order_pickup_tokens from public, anon, authenticated;
revoke all on public.pickup_attempt_locks from public, anon, authenticated;

insert into public.app_settings (key, value)
values
  ('pickup_fail_limit', '5'::jsonb),
  ('pickup_lock_seconds', '60'::jsonb);

-- T07.1. reserve_order locks listings, snapshots price and commission, and
-- queues the reservation messages in the same transaction (CA-11, SR-06, SR-07).

create or replace function public.reserve_order(
  restaurant_id uuid,
  items jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  caller_role public.user_role;
  caller_name text;
  caller_email text;
  caller_phone text;
  caller_status public.customer_status;
  terms_at timestamptz;
  seen jsonb := '{}'::jsonb;
  normalized jsonb;
  elem jsonb;
  listing_id uuid;
  qty int;
  max_orders int;
  max_units int;
  active_orders int;
  rate numeric;
  today date;
  open_now boolean;
  restaurant_active boolean;
  window_id uuid;
  window_start timestamptz;
  window_end timestamptz;
  listing public.listings;
  lines jsonb := '[]'::jsonb;
  line_total numeric(10, 2);
  total numeric(10, 2) := 0;
  item_count int := 0;
  commission_amount numeric(10, 2);
  new_id uuid;
  new_code text;
  token_bytes bytea;
  token_hex text;
  attempt int;
  restaurant_name text;
  restaurant_address text;
  restaurant_user uuid;
  lat float8;
  lng float8;
  directions text;
  support text;
begin
  if caller is null or restaurant_id is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select
    profiles.role,
    profiles.full_name,
    profiles.email,
    profiles.phone,
    profiles.status,
    profiles.terms_accepted_at
  into
    caller_role,
    caller_name,
    caller_email,
    caller_phone,
    caller_status,
    terms_at
  from public.profiles
  where profiles.id = caller
  for update;

  if caller_role is distinct from 'customer' then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  if nullif(btrim(caller_name), '') is null
    or caller_phone is null
    or terms_at is null
  then
    raise exception using errcode = 'P0001', message = 'SI051';
  end if;

  if caller_status = 'suspended' then
    support := public.setting('support_email') #>> '{}';
    raise exception using
      errcode = 'P0001',
      message = 'SI002',
      detail = jsonb_build_object('support_email', support)::text;
  end if;

  max_orders := (public.setting('max_active_orders') #>> '{}')::int;
  select count(*)
  into active_orders
  from public.orders
  where orders.customer_id = caller
    and orders.status = 'reserved';

  if active_orders >= max_orders then
    raise exception using
      errcode = 'P0001',
      message = 'SI003',
      detail = jsonb_build_object('max', max_orders)::text;
  end if;

  if jsonb_typeof(items) is distinct from 'array'
    or jsonb_array_length(items) = 0
  then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  for elem in select value from jsonb_array_elements(items)
  loop
    begin
      listing_id := (elem ->> 'listing_id')::uuid;
      qty := (elem ->> 'quantity')::int;
    exception
      when invalid_text_representation or numeric_value_out_of_range then
        raise exception using errcode = 'P0001', message = 'SI001';
    end;

    if listing_id is null
      or qty is null
      or qty <= 0
      or elem ->> 'quantity' !~ '^[0-9]+$'
    then
      raise exception using errcode = 'P0001', message = 'SI001';
    end if;

    seen := jsonb_set(
      seen,
      array[listing_id::text],
      to_jsonb(coalesce((seen ->> listing_id::text)::int, 0) + qty)
    );
  end loop;

  select coalesce(
    jsonb_agg(
      jsonb_build_object('listing_id', keys.key, 'quantity', keys.value::int)
      order by keys.key::uuid
    ),
    '[]'::jsonb
  )
  into normalized
  from jsonb_each_text(seen) as keys;

  -- Lock in id order so two reservations cannot deadlock on each other.
  perform listings.id
  from public.listings
  where listings.id in (
    select (item ->> 'listing_id')::uuid
    from jsonb_array_elements(normalized) as item
  )
  order by listings.id
  for update;

  today := public.app_today();
  open_now := public.is_open_now(reserve_order.restaurant_id);
  restaurant_active := public.restaurant_is_active(reserve_order.restaurant_id);

  select pickup_windows.id, pickup_windows.starts_at, pickup_windows.ends_at
  into window_id, window_start, window_end
  from public.pickup_windows
  where pickup_windows.restaurant_id = reserve_order.restaurant_id
    and pickup_windows.date = today
    and pickup_windows.ends_at > public.app_now();

  max_units := (public.setting('max_units_per_listing') #>> '{}')::int;

  for elem in
    select value
    from jsonb_array_elements(normalized)
  loop
    listing_id := (elem ->> 'listing_id')::uuid;
    qty := (elem ->> 'quantity')::int;

    select *
    into listing
    from public.listings
    where listings.id = listing_id;

    if not found then
      raise exception using
        errcode = 'P0001',
        message = 'SI006',
        detail = jsonb_build_object('listing_id', listing_id)::text;
    end if;

    if listing.restaurant_id is distinct from reserve_order.restaurant_id then
      raise exception using errcode = 'P0001', message = 'SI007';
    end if;

    if listing.status is distinct from 'live'
      or listing.date is distinct from today
      or window_id is null
      or not open_now
      or not restaurant_active
    then
      raise exception using
        errcode = 'P0001',
        message = 'SI006',
        detail = jsonb_build_object('listing_id', listing_id)::text;
    end if;

    if qty > max_units then
      raise exception using
        errcode = 'P0001',
        message = 'SI004',
        detail = jsonb_build_object('listing_id', listing_id, 'max', max_units)::text;
    end if;

    if qty > listing.quantity - listing.quantity_reserved then
      raise exception using
        errcode = 'P0001',
        message = 'SI005',
        detail = jsonb_build_object(
          'listing_id', listing_id,
          'available', listing.quantity - listing.quantity_reserved
        )::text;
    end if;

    line_total := round(listing.discounted_price * qty, 2);
    total := total + line_total;
    item_count := item_count + qty;
    lines := lines || jsonb_build_array(jsonb_build_object(
      'listing_id', listing.id,
      'name', listing.name,
      'unit_price', listing.discounted_price,
      'original_price', listing.original_price,
      'quantity', qty,
      'line_total', line_total
    ));
  end loop;

  rate := (public.setting('commission_rate') #>> '{}')::numeric;
  commission_amount := round(total * rate, 2);
  caller_name := split_part(btrim(caller_name), ' ', 1);

  new_id := null;
  for attempt in 1..8 loop
    new_code := public.generate_order_code();
    begin
      insert into public.orders (
        code,
        customer_id,
        customer_name,
        restaurant_id,
        pickup_window_id,
        status,
        total,
        commission_rate,
        commission_amount,
        reserved_at
      )
      values (
        new_code,
        caller,
        caller_name,
        reserve_order.restaurant_id,
        window_id,
        'reserved',
        total,
        rate,
        commission_amount,
        public.app_now()
      )
      returning orders.id into new_id;
      exit;
    exception
      when unique_violation then
        new_id := null;
    end;
  end loop;

  if new_id is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  -- Returned once. The database keeps only the hash, so a later read cannot rebuild the QR.
  token_bytes := extensions.gen_random_bytes(16);
  token_hex := encode(token_bytes, 'hex');
  insert into public.order_pickup_tokens (order_id, token_hash)
  values (new_id, extensions.digest(token_bytes, 'sha256'));

  insert into public.order_items (
    order_id,
    listing_id,
    name,
    unit_price,
    original_price,
    quantity,
    line_total
  )
  select
    new_id,
    (line ->> 'listing_id')::uuid,
    line ->> 'name',
    (line ->> 'unit_price')::numeric,
    (line ->> 'original_price')::numeric,
    (line ->> 'quantity')::int,
    (line ->> 'line_total')::numeric
  from jsonb_array_elements(lines) as line;

  update public.listings
  set quantity_reserved = listings.quantity_reserved + (line ->> 'quantity')::int
  from jsonb_array_elements(lines) as line
  where listings.id = (line ->> 'listing_id')::uuid;

  select
    restaurants.name,
    restaurants.address,
    restaurants.user_id,
    extensions.st_y(restaurants.location::extensions.geometry),
    extensions.st_x(restaurants.location::extensions.geometry)
  into restaurant_name, restaurant_address, restaurant_user, lat, lng
  from public.restaurants
  where restaurants.id = reserve_order.restaurant_id;

  if lat is not null and lng is not null then
    directions := 'https://www.google.com/maps/search/?api=1&query='
      || lat::text || ',' || lng::text;
  end if;

  insert into public.outbox (channel, recipient_user_id, template, payload)
  values
    (
      'push',
      caller,
      'order_confirmed',
      jsonb_build_object(
        'name', caller_name,
        'order_id', new_id,
        'route', '/orders/' || new_id::text
      )
    ),
    (
      'email',
      caller,
      'order_confirmation',
      jsonb_build_object(
        'subject', 'You''ve saved it!',
        'name', caller_name,
        'email', caller_email,
        'code', new_code,
        'restaurant_name', restaurant_name,
        'address', restaurant_address,
        'directions_url', directions,
        'window_start', window_start,
        'window_end', window_end,
        'items', (
          select coalesce(jsonb_agg(jsonb_build_object(
            'name', line ->> 'name',
            'quantity', (line ->> 'quantity')::int,
            'line_total', (line ->> 'line_total')::numeric
          )), '[]'::jsonb)
          from jsonb_array_elements(lines) as line
        ),
        'total', total,
        'order_id', new_id
      )
    ),
    (
      'push',
      restaurant_user,
      'new_order',
      jsonb_build_object(
        'item_count', item_count,
        'total', total,
        'window_start', window_start,
        'window_end', window_end,
        'order_id', new_id,
        'route', '/business/orders/' || new_id::text
      )
    );

  return jsonb_build_object(
    'order_id', new_id,
    'code', new_code,
    'total', total,
    'window_start', window_start,
    'window_end', window_end,
    'pickup_token', token_hex
  );
end;
$$;

comment on function public.reserve_order(uuid, jsonb) is
  'Reserves listings for the signed-in customer. All or nothing. Returns pickup_token once. Queues order_confirmed, order_confirmation, and new_order.';

revoke all on function public.reserve_order(uuid, jsonb) from public, anon;
grant execute on function public.reserve_order(uuid, jsonb) to authenticated;

create or replace function public.confirm_pickup(code text)
returns jsonb
language plpgsql
security definer
set search_path = public, extensions
as $$
declare
  caller uuid := auth.uid();
  caller_role public.user_role;
  restaurant uuid;
  raw text;
  token_hex text;
  typed text;
  matched boolean := false;
  picked public.orders;
  window_start timestamptz;
  window_end timestamptz;
  fail_limit int;
  lock_seconds int;
  failures int;
  locked_until timestamptz;
  next_failures int;
  retry_after int;
  item_rows jsonb;
begin
  if caller is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  select profiles.role
  into caller_role
  from public.profiles
  where profiles.id = caller;

  restaurant := public.my_restaurant_id();

  if caller_role is distinct from 'restaurant' or restaurant is null then
    raise exception using errcode = 'P0001', message = 'SI001';
  end if;

  fail_limit := (public.setting('pickup_fail_limit') #>> '{}')::int;
  lock_seconds := (public.setting('pickup_lock_seconds') #>> '{}')::int;

  insert into public.pickup_attempt_locks (restaurant_id, failures)
  values (restaurant, 0)
  on conflict (restaurant_id) do nothing;

  select locks.failures, locks.locked_until
  into failures, locked_until
  from public.pickup_attempt_locks as locks
  where locks.restaurant_id = restaurant
  for update;

  if locked_until is not null and locked_until > public.app_now() then
    retry_after := greatest(
      1,
      ceil(extract(epoch from (locked_until - public.app_now())))::int
    );
    -- Returned, not raised, so the pause row is not rolled back.
    return jsonb_build_object(
      'error', 'SI035',
      'detail', jsonb_build_object('retry_after_seconds', retry_after)
    );
  end if;

  if locked_until is not null and locked_until <= public.app_now() then
    failures := 0;
    locked_until := null;
    update public.pickup_attempt_locks as locks
    set failures = 0, locked_until = null
    where locks.restaurant_id = restaurant;
  end if;

  raw := regexp_replace(btrim(coalesce(code, '')), '[[:space:]]+', '', 'g');
  if left(lower(raw), 10) = 'saveit:v1:' then
    raw := substring(raw from 11);
  end if;

  token_hex := null;
  typed := null;
  if raw ~ '^[0-9a-fA-F]{32}$' then
    token_hex := lower(raw);
  elsif upper(raw) ~ '^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{6}$' then
    typed := upper(raw);
  end if;

  if token_hex is not null then
    select orders.*
    into picked
    from public.orders
    join public.order_pickup_tokens as tokens
      on tokens.order_id = orders.id
    where orders.restaurant_id = restaurant
      and tokens.token_hash = extensions.digest(decode(token_hex, 'hex'), 'sha256');
    matched := FOUND;
  elsif typed is not null then
    select orders.*
    into picked
    from public.orders
    where orders.restaurant_id = restaurant
      and btrim(orders.code::text) = typed;
    matched := FOUND;
  end if;

  if not matched then
    next_failures := failures + 1;
    update public.pickup_attempt_locks as locks
    set
      failures = next_failures,
      locked_until = case
        when next_failures >= fail_limit
          then public.app_now() + make_interval(secs => lock_seconds)
        else null
      end
    where locks.restaurant_id = restaurant;

    -- Returned, not raised, so this miss survives for the next call.
    return jsonb_build_object('error', 'SI030');
  end if;

  select windows.starts_at, windows.ends_at
  into window_start, window_end
  from public.pickup_windows as windows
  where windows.id = picked.pickup_window_id;

  if picked.status = 'collected' then
    raise exception using
      errcode = 'P0001',
      message = 'SI031',
      detail = jsonb_build_object('collected_at', picked.collected_at)::text;
  elsif picked.status = 'cancelled' then
    raise exception using
      errcode = 'P0001',
      message = 'SI033',
      detail = jsonb_build_object('reason', picked.cancel_reason)::text;
  elsif picked.status = 'expired' or public.app_now() > window_end then
    raise exception using errcode = 'P0001', message = 'SI032';
  elsif picked.status is distinct from 'reserved' then
    raise exception using errcode = 'P0001', message = 'SI030';
  elsif public.app_now() < window_start then
    raise exception using
      errcode = 'P0001',
      message = 'SI034',
      detail = jsonb_build_object('starts_at', window_start)::text;
  end if;

  update public.orders
  set status = 'collected', collected_at = public.app_now()
  where orders.id = picked.id;

  delete from public.pickup_attempt_locks as locks
  where locks.restaurant_id = restaurant;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'name', lines.name,
        'quantity', lines.quantity,
        'line_total', lines.line_total
      )
      order by lines.name
    ),
    '[]'::jsonb
  )
  into item_rows
  from public.order_items as lines
  where lines.order_id = picked.id;

  return jsonb_build_object(
    'order_id', picked.id,
    'customer_name', picked.customer_name,
    'items', item_rows,
    'total', picked.total
  );
end;
$$;

comment on function public.confirm_pickup(text) is
  'Collects a reserved order by the typed code or the QR token. A miss or a pause is returned as {error} so the counter is kept.';

revoke all on function public.confirm_pickup(text) from public, anon;
grant execute on function public.confirm_pickup(text) to authenticated;
