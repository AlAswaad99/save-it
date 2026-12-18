import type { SupabaseClient } from "npm:@supabase/supabase-js@2";

export async function deviceTokens(
  supabase: SupabaseClient,
  userId: string | null,
): Promise<string[]> {
  if (!userId) {
    return [];
  }
  const { data, error } = await supabase
    .from("device_tokens")
    .select("token")
    .eq("user_id", userId);
  if (error || !data) throw new Error("device lookup failed");
  return data.map((row) => String(row.token));
}
