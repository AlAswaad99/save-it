-- T09.4. The caller supplies the actor and account only after authorizing them.
create function public._write_restaurant(
  actor uuid, account uuid, login text, target uuid, form jsonb
) returns void language plpgsql security definer set search_path = '' as $$
declare
  rid uuid := coalesce(target, gen_random_uuid());
  title text := nullif(btrim(form->>'name'), '');
  phone_number text := form->>'phone';
  logo text := nullif(form->>'logo_path', '');
  place jsonb := form->'place';
  lat float8 := (place #>> '{location,latitude}')::float8;
  lng float8 := (place #>> '{location,longitude}')::float8;
  pin extensions.geography;
begin
  if not exists (select from public.profiles where id = actor and role = 'admin' and is_active)
    or title is null or phone_number is null
    or jsonb_array_length(form->'hours') is distinct from 7
    or (target is null and (account is null or login is null or logo is null))
  then raise exception 'Invalid restaurant'; end if;

  if place is not null then
    if nullif(btrim(place->>'id'), '') is null or nullif(btrim(place->>'formattedAddress'), '') is null
      or lat is null or lng is null or lat not between -90 and 90 or lng not between -180 and 180
    then raise exception 'Invalid place'; end if;
    pin := extensions.st_setsrid(extensions.st_makepoint(lng, lat),4326)::extensions.geography;
  elsif target is null then
    raise exception 'Select an address';
  end if;

  if target is null then
    insert into public.restaurants(id,user_id,login_email,name,phone,area_id,logo_path,address,place_id,location)
    values (rid,account,login,title,phone_number,(form->>'area_id')::smallint,logo,
            place->>'formattedAddress',place->>'id',pin);
  else
    update public.restaurants set name = title, phone = phone_number,
      area_id = (form->>'area_id')::smallint, logo_path = coalesce(logo,logo_path),
      address = coalesce(place->>'formattedAddress',address),
      place_id = coalesce(place->>'id',place_id), location = coalesce(pin,location),
      updated_at = now()
    where id = rid returning user_id into account;
    if not found then raise exception 'Unknown restaurant'; end if;
  end if;

  update public.profiles set role = 'restaurant', full_name = title, phone = phone_number
    where id = account and role in ('customer','restaurant');
  if not found then raise exception 'Invalid account'; end if;

  insert into public.opening_hours(restaurant_id,weekday,is_closed,opens_at,closes_at)
  select rid, (day_number-1)::smallint, (h->>'is_closed')::boolean,
    case when not (h->>'is_closed')::boolean then (h->>'opens_at')::time end,
    case when not (h->>'is_closed')::boolean then (h->>'closes_at')::time end
  from jsonb_array_elements(form->'hours') with ordinality as days(h,day_number)
  on conflict (restaurant_id,weekday) do update set
    is_closed = excluded.is_closed, opens_at = excluded.opens_at, closes_at = excluded.closes_at;

  insert into public.audit_log(actor_id,action,target_type,target_id)
    values (actor,case when target is null then 'create_restaurant' else 'edit_restaurant' end,'restaurant',rid);
end;
$$;
revoke all on function public._write_restaurant(uuid,uuid,text,uuid,jsonb) from public, anon, authenticated;

-- GoTrue may attach admin metadata in a second write inside its transaction.
-- On insert this trigger runs after on_auth_user_created (alphabetical order).
-- Any failure aborts the Auth insert too. Keep the setup payload out of future JWTs.
create function public._provision_restaurant() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform public._write_restaurant((new.raw_app_meta_data->>'created_by')::uuid,
    new.id, lower(new.email), null, new.raw_app_meta_data->'restaurant_setup');
  update auth.users set raw_app_meta_data = raw_app_meta_data - 'restaurant_setup' - 'created_by'
    where id = new.id;
  return new;
end;
$$;
revoke all on function public._provision_restaurant() from public, anon, authenticated;

create trigger provision_restaurant
after insert or update of raw_app_meta_data on auth.users for each row
when (new.raw_app_meta_data->>'role' = 'restaurant' and new.raw_app_meta_data ? 'restaurant_setup')
execute function public._provision_restaurant();

create function public.admin_edit_restaurant(target uuid, form jsonb)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_admin() or target is null then raise exception 'SI001'; end if;
  perform public._write_restaurant(auth.uid(),null,null,target,form);
end;
$$;
revoke all on function public.admin_edit_restaurant(uuid,jsonb) from public, anon;
grant execute on function public.admin_edit_restaurant(uuid,jsonb) to authenticated;

-- PostgREST serializes geography as EWKB. Return a readable pin for the edit form.
create function public.address_pin(public.restaurants) returns jsonb
language sql stable strict security invoker set search_path = '' as $$
  select extensions.st_asgeojson(($1).location)::jsonb;
$$;
revoke all on function public.address_pin(public.restaurants) from public, anon;
grant execute on function public.address_pin(public.restaurants) to authenticated;
