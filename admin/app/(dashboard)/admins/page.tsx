import { AdminsManager, type AdminRow } from "@/features/admins/admins-manager";
import { requireAdmin } from "@/lib/require-admin";

export const instant = false;

export default async function AdminsPage() {
  const { supabase, profile } = await requireAdmin();
  const { data } = await supabase
    .from("profiles")
    .select("id, full_name, email, is_active")
    .eq("role", "admin")
    .order("full_name", { ascending: true });

  const admins = (data ?? []) as AdminRow[];

  return <AdminsManager admins={admins} currentUserId={profile.id} />;
}
