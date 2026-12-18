"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";
import { AddressSearch } from "@/features/restaurants/address-search";
import { saveRestaurant } from "@/app/(dashboard)/restaurants/actions";
import { createClient } from "@/lib/supabase/client";

const days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
const field = "mt-1 block w-full rounded-xl border bg-background px-3 py-2";
type Hours = { weekday: number; is_closed: boolean; opens_at: string | null; closes_at: string | null };
type Restaurant = {
  id: string; name: string; login_email: string; phone: string; area_id: number;
  status: string; address: string; location?: { coordinates?: number[] }; opening_hours: Hours[];
};

function Day({ index, saved }: { index: number; saved?: Hours }) {
  const [closed, setClosed] = useState(saved?.is_closed ?? false);
  const day = days[index];
  return <div className="grid grid-cols-2 items-center gap-3 border-t py-3 sm:grid-cols-4">
    <strong>{day}</strong>
    <label className="flex items-center gap-2">
      <input type="checkbox" name={"closed" + index} checked={closed}
        onChange={e => setClosed(e.target.checked)} /> Closed
    </label>
    <input aria-label={day + " opening time"} name={"open" + index} type="time"
      className={field} disabled={closed} required defaultValue={saved?.opens_at?.slice(0,5)} />
    <input aria-label={day + " closing time"} name={"close" + index} type="time"
      className={field} disabled={closed} required defaultValue={saved?.closes_at?.slice(0,5)} />
  </div>;
}

export function RestaurantForm({ areas, restaurant, logo }: {
  areas: { id: number; name: string }[]; restaurant?: Restaurant; logo: string | null;
}) {
  const router = useRouter();
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const coords = restaurant?.location?.coordinates;

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    const data = new FormData(event.currentTarget);
    const hours = days.map((_, i) => ({
      is_closed: data.has("closed" + i), opens_at: data.get("open" + i), closes_at: data.get("close" + i),
    }));
    const invalid = hours.findIndex(h => !h.is_closed && h.opens_at === h.closes_at);
    if (invalid >= 0) return setError("Choose different opening and closing times for " + days[invalid] + ".");
    const file = data.get("logo") as File;
    if (file.size > 1048576 || (file.size && !["image/jpeg","image/png","image/webp"].includes(file.type))) {
      return setError("Choose a JPEG, PNG or WebP logo up to 1 MB.");
    }
    if (!file.size && !logo) return setError("Select a restaurant logo.");
    const bucket = createClient()?.storage.from("restaurant-logos");
    if (!bucket) return setError("Storage is unavailable.");
    setBusy(true);
    setError("");
    try {
      let path;
      if (file.size) {
        path = crypto.randomUUID() + "." + file.type.split("/")[1];
        const upload = await bucket.upload(path, file);
        if (upload.error) return setError("Could not upload the logo. Please retry.");
      }
      const place = data.get("place");
      const problem = await saveRestaurant(restaurant?.id, String(data.get("email")), {
        name: data.get("name"), phone: String(data.get("phone")).replace(/[\s()-]/g, ""),
        area_id: Number(data.get("area")), hours, logo_path: path,
        ...(place ? { place: JSON.parse(String(place)) } : {}),
      });
      if (problem) {
        if (path) await bucket.remove([path]);
        return setError(problem);
      }
      router.replace("/restaurants");
      router.refresh();
    } catch {
      setError("Could not confirm the save. Check the restaurant list before retrying.");
    } finally {
      setBusy(false);
    }
  }

  return <form onSubmit={submit} className="mx-auto max-w-3xl space-y-5 text-sm">
    <Link href="/restaurants" className="font-medium text-primary">← Restaurants</Link>
    <h1 className="text-3xl font-semibold">{restaurant ? "Edit restaurant" : "Add restaurant"}</h1>
    <fieldset disabled={busy} className="space-y-5 rounded-2xl border bg-card p-6">
      <label className="block">Restaurant name
        <input className={field} name="name" defaultValue={restaurant?.name} required />
      </label>
      <label className="block">Logo · JPEG, PNG or WebP up to 1 MB
        <input className={field} name="logo" type="file" required={!logo} accept="image/jpeg,image/png,image/webp" />
      </label>
      {logo && <a href={logo} target="_blank" rel="noreferrer" className="text-primary">View current logo</a>}
      <div className="grid gap-4 sm:grid-cols-2">
        <label>Manager email (login)
          <input className={field} type="email" name="email" required readOnly={!!restaurant}
            defaultValue={restaurant?.login_email} />
        </label>
        <label>Manager phone
          <input className={field} name="phone" type="tel" required placeholder="+971 50 123 4567"
            pattern="[+][1-9][0-9 ]{6,20}" title="Include the country code, for example +971 50 123 4567"
            defaultValue={restaurant?.phone} />
        </label>
      </div>
      <label className="block">Area
        <select className={field} name="area" required defaultValue={restaurant?.area_id ?? ""}>
          <option value="">Choose an area</option>
          {areas.map(area => <option key={area.id} value={area.id}>{area.name}</option>)}
        </select>
      </label>
      <AddressSearch current={restaurant?.address ? restaurant.address +
        (coords ? " · " + coords[1] + ", " + coords[0] : "") : undefined} />
      <h2 className="text-lg font-semibold">Opening hours · Dubai time</h2>
      <p>For overnight hours, choose a closing time earlier than the opening time.</p>
      {days.map((day, i) => <Day key={day} index={i}
        saved={restaurant?.opening_hours.find(h => h.weekday === i)} />)}
    </fieldset>
    {error && <p role="alert" className="text-destructive">{error}</p>}
    <div className="flex items-center justify-end gap-5">
      <Link href="/restaurants">Cancel</Link>
      <button disabled={busy} className="rounded-xl bg-primary px-5 py-3 font-semibold text-primary-foreground">
        {busy ? "Saving…" : restaurant ? "Save changes" : "Create restaurant"}
      </button>
    </div>
  </form>;
}
