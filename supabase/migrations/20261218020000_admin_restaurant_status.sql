-- T09.5. Keep ownership, login and status out of direct REST edits.
revoke update on public.restaurants from authenticated;
grant update(name,phone,area_id,address,location,place_id,logo_path,updated_at)
  on public.restaurants to authenticated;
