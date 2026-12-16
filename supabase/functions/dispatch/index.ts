import { createClient, type SupabaseClient } from "npm:@supabase/supabase-js@2";
import { renderEmail } from "../_shared/emails/render.ts";
import { fcmAccount, sendPush } from "../_shared/fcm.ts";
import { pushContent } from "../_shared/push_copy.ts";

type OutboxRow = {
  id: string;
  channel: "push" | "email";
  recipient_user_id: string | null;
  template: string;
  payload: Record<string, unknown>;
  attempts: number;
};

Deno.serve(async (request) => {
  if (request.method !== "POST") {
    return json({ error: "method" }, 405);
  }
  const secret = Deno.env.get("DISPATCH_SECRET") ?? "";
  const given = request.headers.get("x-dispatch-secret") ?? "";
  if (secret.length < 16 || given !== secret) {
    return json({ error: "unauthorized" }, 401);
  }

  const supabase = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
  );
  const claimed = await supabase.rpc("claim_outbox", { batch_size: 20 });
  if (claimed.error || !Array.isArray(claimed.data)) {
    return json({ error: claimed.error?.message ?? "claim failed" }, 500);
  }

  const support = await supportEmail(supabase);
  let sent = 0;
  let failed = 0;
  for (const row of claimed.data as OutboxRow[]) {
    const result = await deliver(supabase, row, support);
    const finished = await supabase.rpc("finish_outbox", {
      outbox_id: row.id,
      succeeded: result.ok,
      error_text: result.error,
    });
    if (finished.error || !result.ok) {
      failed += 1;
    } else {
      sent += 1;
    }
  }

  return json({ claimed: claimed.data.length, sent, failed }, 200);
});

async function deliver(
  supabase: SupabaseClient,
  row: OutboxRow,
  support: string,
): Promise<{ ok: boolean; error: string | null }> {
  if (row.channel === "push") {
    return deliverPush(supabase, row);
  }
  if (row.channel === "email") {
    return deliverEmail(supabase, row, support);
  }
  return { ok: false, error: "unknown channel" };
}

async function deliverPush(
  supabase: SupabaseClient,
  row: OutboxRow,
): Promise<{ ok: boolean; error: string | null }> {
  const content = pushContent(row.template, row.payload ?? {});
  if (!content) {
    return { ok: false, error: "unknown template" };
  }
  const account = fcmAccount();
  if (!account) {
    return { ok: false, error: "fcm not configured" };
  }
  const tokens = await deviceTokens(supabase, row.recipient_user_id);
  if (tokens.length === 0) {
    return { ok: true, error: null };
  }
  const data: Record<string, string> = { template: row.template };
  for (const key of ["route", "order_id"]) {
    const value = row.payload?.[key];
    if (value !== null && value !== undefined) {
      data[key] = String(value);
    }
  }
  const sent = await sendPush(account, tokens, { ...content, data });
  if (sent.invalidTokens.length > 0) {
    await supabase.from("device_tokens").delete().in("token", sent.invalidTokens);
  }
  return { ok: sent.ok, error: sent.error };
}

async function deliverEmail(
  supabase: SupabaseClient,
  row: OutboxRow,
  support: string,
): Promise<{ ok: boolean; error: string | null }> {
  const rendered = renderEmail(row.template, row.payload ?? {}, support);
  if (!rendered) {
    return { ok: false, error: "unknown template" };
  }
  const email = await recipientEmail(supabase, row);
  if (!email) {
    return { ok: false, error: "no email" };
  }
  const key = Deno.env.get("RESEND_API_KEY") ?? "";
  if (key === "") {
    return { ok: false, error: "resend not configured" };
  }
  const from = Deno.env.get("RESEND_FROM") ?? "Save It <onboarding@resend.dev>";
  let response: Response;
  try {
    response = await fetch("https://api.resend.com/emails", {
      method: "POST",
      headers: {
        Authorization: `Bearer ${key}`,
        "Content-Type": "application/json",
        "Idempotency-Key": row.id,
      },
      body: JSON.stringify({
        from,
        to: [email],
        subject: rendered.subject,
        html: rendered.html,
        text: rendered.text,
      }),
    });
  } catch (error) {
    return { ok: false, error: error instanceof Error ? error.message : "resend failed" };
  }
  if (!response.ok) {
    return { ok: false, error: `resend ${response.status}` };
  }
  return { ok: true, error: null };
}

async function deviceTokens(
  supabase: SupabaseClient,
  userId: string | null,
): Promise<string[]> {
  if (!userId) {
    return [];
  }
  const { data } = await supabase
    .from("device_tokens")
    .select("token")
    .eq("user_id", userId);
  return (data ?? []).map((row) => String(row.token));
}

async function recipientEmail(
  supabase: SupabaseClient,
  row: OutboxRow,
): Promise<string | null> {
  const fromPayload = row.payload?.email;
  if (typeof fromPayload === "string" && fromPayload.includes("@")) {
    return fromPayload;
  }
  if (!row.recipient_user_id) {
    return null;
  }
  const { data } = await supabase
    .from("profiles")
    .select("email")
    .eq("id", row.recipient_user_id)
    .maybeSingle();
  const email = data?.email;
  return typeof email === "string" && email.includes("@") ? email : null;
}

async function supportEmail(supabase: SupabaseClient): Promise<string> {
  const { data } = await supabase
    .from("app_settings")
    .select("value")
    .eq("key", "support_email")
    .maybeSingle();
  return typeof data?.value === "string" && data.value.includes("@")
    ? data.value
    : "contact@arisehub.org";
}

function json(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });
}
