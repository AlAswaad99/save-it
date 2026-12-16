import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { adminClients, isUuid, json, rpcError } from "../_shared/admin_http.ts";

type CreateBody = {
  action?: string;
  full_name?: string;
  email?: string;
  password?: string;
  user_id?: string;
};

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return json({ error: "SI001" }, 405);
  }

  const clients = await adminClients(request.headers.get("Authorization") ?? "");
  if ("error" in clients) {
    return clients.error;
  }

  let body: CreateBody;
  try {
    body = await request.json();
  } catch {
    return json({ error: "SI001" }, 400);
  }

  if (body.action === "deactivate") {
    return deactivate(clients.userClient, clients.serviceClient, body.user_id ?? "");
  }
  if (body.action === "create") {
    return createAdmin(clients.userClient, clients.serviceClient, body);
  }
  return json({ error: "SI001" }, 400);
});

async function createAdmin(
  userClient: SupabaseClient,
  serviceClient: SupabaseClient,
  body: CreateBody,
): Promise<Response> {
  const fullName = body.full_name?.trim() ?? "";
  const email = body.email?.trim().toLowerCase() ?? "";
  const password = body.password ?? "";
  if (fullName === "" || !email.includes("@")) {
    return json({ error: "SI001" }, 400);
  }
  if (password.length < 12) {
    return json({ error: "password_too_short" }, 400);
  }

  const created = await serviceClient.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    app_metadata: { role: "admin", user_role: "admin" },
  });
  if (created.error || !created.data.user) {
    const message = created.error?.message ?? "";
    if (/already|registered|exists/i.test(message)) {
      return json({ error: "email_in_use" }, 409);
    }
    return json({ error: "SI001" }, 400);
  }

  const userId = created.data.user.id;
  const registered = await userClient.rpc("admin_register_admin", {
    target_id: userId,
    full_name: fullName,
  });
  if (registered.error) {
    await serviceClient.auth.admin.deleteUser(userId);
    return rpcError(registered.error);
  }

  return json({ ok: true, user_id: userId }, 200);
}

async function deactivate(
  userClient: SupabaseClient,
  serviceClient: SupabaseClient,
  targetId: string,
): Promise<Response> {
  if (!isUuid(targetId)) {
    return json({ error: "SI001" }, 400);
  }

  const deactivated = await userClient.rpc("admin_deactivate_admin", {
    target_id: targetId,
  });
  if (deactivated.error) {
    return rpcError(deactivated.error);
  }

  // A long ban is how Auth keeps a deactivated admin from signing in.
  const banned = await serviceClient.auth.admin.updateUserById(targetId, {
    ban_duration: "876000h",
  });
  if (banned.error) {
    await serviceClient.from("profiles").update({ is_active: true }).eq("id", targetId);
    return json({ error: "SI001" }, 500);
  }

  return json({ ok: true }, 200);
}
