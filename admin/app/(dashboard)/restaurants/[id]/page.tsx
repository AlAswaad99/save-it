import { notFound } from "next/navigation";
import { requireAdmin } from "@/lib/require-admin";
import { RestaurantForm } from "@/features/restaurants/restaurant-form";

export const instant = false;

export default async function RestaurantPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const { supabase } = await requireAdmin();
  const areas = await supabase.from("areas").select("id,name").order("sort");
  if (areas.error) throw new Error("Could not load areas.");
  const existing = id === "new" ? null : await supabase.from("restaurants")
    .select("id,name,login_email,phone,area_id,address,location:address_pin,logo_path,status,opening_hours(*)")
    .eq("id", id).maybeSingle();
  if (existing?.error) throw new Error("Could not load the restaurant.");
  if (existing && !existing.data) notFound();
  const row = existing?.data ?? undefined;
  const logo = row?.logo_path
    ? supabase.storage.from("restaurant-logos").getPublicUrl(row.logo_path).data.publicUrl
    : null;
  return <RestaurantForm key={id} areas={areas.data} restaurant={row} logo={logo} />;
}
