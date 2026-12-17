import { adminClients, json } from "../_shared/admin_http.ts";

Deno.serve(async (request) => {
  if (request.method !== "POST") return json({ error: "SI001" }, 405);
  const clients = await adminClients(request.headers.get("Authorization") ?? "");
  if ("error" in clients) return clients.error;
  const { userClient, serviceClient } = clients;
  const admin = await userClient.rpc("is_admin");
  if (admin.data !== true) return json({ error: "SI001" }, 403);

  const body = await request.json().catch(() => null);
  if (typeof body?.email !== "string" || !body.form || !Array.isArray(body.form.hours)
    || body.form.hours.length !== 7) {
    return json({ error: "invalid_restaurant" }, 400);
  }
  const { data: { user } } = await userClient.auth.getUser();
  if (!user) return json({ error: "SI001" }, 403);

  // The Auth metadata trigger provisions the profile, restaurant and hours in this transaction.
  const { data, error } = await serviceClient.auth.admin.createUser({
    email: body.email.trim().toLowerCase(),
    email_confirm: true,
    app_metadata: {
      role: "restaurant",
      user_role: "restaurant",
      created_by: user.id,
      restaurant_setup: body.form,
    },
  });
  if (error || !data.user) {
    if (/already|registered|exists/i.test(error?.message ?? "")) {
      return json({ error: "email_in_use" }, 409);
    }
    return json({ error: "invalid_restaurant" }, 400);
  }
  return json({ ok: true, user_id: data.user.id }, 200);
});
