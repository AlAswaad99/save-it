import { messageForCode } from "@/lib/errors";
import { createClient } from "@/lib/supabase/client";
import { supabaseEnv } from "@/lib/supabase/env";

export async function callAdminFunction(
  name: "admin-create-admin" | "admin-reset-password",
  body: Record<string, unknown>,
): Promise<{ error?: string; password?: string }> {
  const supabase = createClient();
  const env = supabaseEnv();
  if (!supabase || !env) {
    return { error: "Supabase is not configured for this deployment." };
  }

  const { data: sessionData } = await supabase.auth.getSession();
  const token = sessionData.session?.access_token;
  if (!token) {
    return { error: "You need to sign in again." };
  }

  let response: Response;
  try {
    response = await fetch(`${env.url}/functions/v1/${name}`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        apikey: env.key,
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
  } catch {
    return { error: "The request could not be sent." };
  }

  const payload = (await response.json().catch(() => null)) as {
    error?: string;
    password?: string;
  } | null;
  if (!response.ok || payload?.error) {
    return { error: messageForCode(payload?.error ?? "SI001") };
  }
  return { password: payload?.password };
}
