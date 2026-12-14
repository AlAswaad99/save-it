import { createClient } from "npm:@supabase/supabase-js@2";

// The SQL function does the anonymising and the auth delete in one transaction.
// This wrapper is what the app calls, with the customer's own JWT.

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return json({ error: "SI001" }, 405);
  }

  const authorization = request.headers.get("Authorization") ?? "";
  if (!authorization.toLowerCase().startsWith("bearer ")) {
    return json({ error: "SI001" }, 401);
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_ANON_KEY") ?? "",
    { global: { headers: { Authorization: authorization } } },
  );

  const { error } = await supabase.rpc("delete_own_account");
  if (error) {
    const code = error.message.match(/SI\d{3}/)?.[0] ?? "SI001";
    let detail: unknown;
    if (error.details) {
      try {
        detail = JSON.parse(error.details);
      } catch {
        detail = error.details;
      }
    }
    const status = code === "SI060" ? 409 : 400;
    return json({ error: code, detail }, status);
  }

  return json({ ok: true }, 200);
});

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
