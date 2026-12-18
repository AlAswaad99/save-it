"use server";

import { requireAdmin } from "@/lib/require-admin";

export async function saveRestaurant(id: string | undefined, email: string, form: Record<string, unknown>) {
  const { supabase } = await requireAdmin();
  const invalid = "Check the restaurant details, address and opening hours and try again.";
  if (id) {
    const { error } = await supabase.rpc("admin_edit_restaurant", { target: id, form });
    return error ? invalid : null;
  }
  const { data, error } = await supabase.functions.invoke("admin-create-restaurant", {
    body: { email, form },
  });
  if (error?.context?.status === 409) return "An account with this email already exists.";
  if (error && error.context?.status !== 400) throw new Error("Could not confirm creation.");
  return data?.ok ? null : invalid;
}
