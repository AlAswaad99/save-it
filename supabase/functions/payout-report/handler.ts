import { createClient } from "npm:@supabase/supabase-js@2";
import { isUuid } from "../_shared/admin_http.ts";
import { csv, type Payout, pdf } from "./report.ts";

const headers = {
  "Cache-Control": "private, no-store",
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, apikey, x-client-info, content-type",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Expose-Headers": "Content-Disposition",
};

function error(status: number, message: string) {
  return Response.json({ error: message }, { status, headers });
}

export async function handle(request: Request) {
  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers });
  }
  if (request.method !== "GET") return error(405, "GET required");
  const auth = request.headers.get("authorization");
  if (!auth || !/^Bearer \S+$/i.test(auth)) return error(401, "SI001");

  const params = new URL(request.url).searchParams;
  const month = params.get("month") ?? "";
  const format = params.get("format");
  const restaurant = params.get("restaurant_id");
  if (
    !/^(?!0000)\d{4}-(0[1-9]|1[0-2])$/.test(month) ||
    (format !== "pdf" && format !== "csv") ||
    (restaurant !== null && !isUuid(restaurant))
  ) {
    return error(
      400,
      "Expected month YYYY-MM, format pdf or csv and an optional restaurant UUID",
    );
  }

  try {
    const client = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!,
      {
        global: { headers: { Authorization: auth } },
        auth: { persistSession: false, autoRefreshToken: false },
      },
    );
    const { data, error: failure, status } = await client.rpc(
      "payout_summary",
      {
        month: month + "-01",
        restaurant_id: restaurant,
      },
    );
    if (status === 401) return error(401, "SI001");
    if (failure?.message === "SI001") return error(403, "SI001");
    if (failure || !data) return error(500, "Report unavailable");

    const report = data as Payout;
    const body = format === "pdf"
      ? new Uint8Array(await pdf(report))
      : csv(report);
    return new Response(body, {
      headers: {
        ...headers,
        "Content-Type": format === "pdf"
          ? "application/pdf"
          : "text/csv; charset=utf-8",
        "Content-Disposition": 'attachment; filename="save-it-' +
          report.restaurant_id +
          "-" + month + "." + format + '"',
      },
    });
  } catch {
    return error(500, "Report unavailable");
  }
}
