import { NextResponse } from "next/server";
import { ordersCsv, validRestaurantFilter, type OrderCsvRow } from "@/lib/orders-csv";
import { requireAdmin } from "@/lib/require-admin";

export async function GET(request: Request) {
  const { supabase } = await requireAdmin();
  const url = new URL(request.url);
  const dateFrom = url.searchParams.get("from") ?? "";
  const dateTo = url.searchParams.get("to") ?? "";
  const restaurant = url.searchParams.get("restaurant");
  if (!validRestaurantFilter(url.searchParams.getAll("restaurant")) || !isDate(dateFrom) || !isDate(dateTo) || dateFrom > dateTo) {
    return NextResponse.json({ error: "SI001" }, { status: 400 });
  }

  type Row = OrderCsvRow & { cursor_time: string; cursor_id: string };
  type Page = { rows: Row[]; export_id: string };
  async function load(previous?: Page): Promise<Page> {
    const cursor = previous?.rows.at(-1);
    const { data, error } = await supabase.rpc("admin_export_orders_page", {
      date_from: dateFrom,
      date_to: dateTo,
      restaurant_id: restaurant,
      after_time: cursor?.cursor_time ?? null,
      after_id: cursor?.cursor_id ?? null,
      export_id: previous?.export_id ?? null,
    });
    if (error || !Array.isArray(data?.rows) || !data.export_id) {
      throw new Error("Export failed");
    }
    return data;
  }

  let page: Page;
  try {
    page = await load();
  } catch {
    return NextResponse.json({ error: "SI001" }, { status: 400 });
  }
  const encoder = new TextEncoder();
  let first = true;
  const csv = new ReadableStream<Uint8Array>({
    async pull(controller) {
      if (!first) page = await load(page);
      if (first || page.rows.length) {
        controller.enqueue(encoder.encode(ordersCsv(page.rows, first)));
      }
      first = false;
      if (page.rows.length < 250) controller.close();
    },
  });
  return new NextResponse(csv, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="save-it-orders-${dateFrom}-${dateTo}.csv"`,
    },
  });
}

function isDate(value: string): boolean {
  return /^\d{4}-\d{2}-\d{2}$/.test(value);
}
