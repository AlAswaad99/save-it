import { adminClients, isUuid, json, rpcError, temporaryPassword } from "../_shared/admin_http.ts";

type ResetBody = {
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

  let body: ResetBody;
  try {
    body = await request.json();
  } catch {
    return json({ error: "SI001" }, 400);
  }

  const targetId = body.user_id ?? "";
  if (!isUuid(targetId)) {
    return json({ error: "SI001" }, 400);
  }

  const noted = await clients.userClient.rpc("admin_note_password_reset", {
    target_id: targetId,
  });
  if (noted.error) {
    return rpcError(noted.error);
  }

  const password = temporaryPassword();
  const updated = await clients.serviceClient.auth.admin.updateUserById(targetId, {
    password,
  });
  if (updated.error) {
    return json({ error: "SI001" }, 500);
  }

  return json({ ok: true, password }, 200);
});
