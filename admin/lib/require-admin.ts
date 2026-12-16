import { connection } from "next/server";
import { redirect } from "next/navigation";
import { isActiveAdmin } from "@/lib/admin-access";
import { createClient } from "@/lib/supabase/server";

export type AdminProfile = {
  id: string;
  full_name: string | null;
  email: string | null;
};

export async function requireAdmin() {
  await connection();
  const supabase = await createClient();
  if (!supabase) {
    redirect("/login");
  }

  const { data: userData } = await supabase.auth.getUser();
  const user = userData.user;
  if (!user) {
    redirect("/login");
  }

  const { data: profile } = await supabase
    .from("profiles")
    .select("id, full_name, email, role, is_active")
    .eq("id", user.id)
    .maybeSingle();

  if (
    !profile ||
    !isActiveAdmin({
      profile,
      appMetadata: user.app_metadata,
    })
  ) {
    await supabase.auth.signOut();
    redirect("/login");
  }

  return {
    supabase,
    profile: {
      id: profile.id,
      full_name: profile.full_name,
      email: profile.email,
    } satisfies AdminProfile,
  };
}
