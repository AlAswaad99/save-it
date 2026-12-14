import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";

export function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}

export function rpcError(error: { message: string }): Response {
  const code = error.message.match(/SI\d{3}/)?.[0] ?? "SI001";
  const status = code === "SI070" ? 403 : 400;
  return json({ error: code }, status);
}

export function isUuid(value: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
    value,
  );
}

// 12 unambiguous letters and digits, shown in three groups (A-10).
export function temporaryPassword(): string {
  const alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
  const bytes = crypto.getRandomValues(new Uint8Array(12));
  const chars = Array.from(bytes, (byte) => alphabet[byte % alphabet.length]);
  return `${chars.slice(0, 4).join("")}-${chars.slice(4, 8).join("")}-${
    chars.slice(8, 12).join("")
  }`;
}

export async function adminClients(
  authorization: string,
): Promise<
  | { error: Response }
  | { userClient: SupabaseClient; serviceClient: SupabaseClient }
> {
  if (!authorization.toLowerCase().startsWith("bearer ")) {
    return { error: json({ error: "SI001" }, 401) };
  }

  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const anon = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  const userClient = createClient(url, anon, {
    global: { headers: { Authorization: authorization } },
    auth: { autoRefreshToken: false, persistSession: false },
  });
  const serviceClient = createClient(url, serviceKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  const { data, error } = await userClient.auth.getUser();
  if (error || !data.user) {
    return { error: json({ error: "SI001" }, 401) };
  }

  return { userClient, serviceClient };
}
