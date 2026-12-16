import { NextResponse } from "next/server";
import { ordersCsv, type OrderCsvRow } from "@/lib/orders-csv";
import { requireAdmin } from "@/lib/require-admin";

export async function GET(request: Request) {
  const { supabase } = await requireAdmin();
  const url = new URL(request.url);
  const dateFrom = url.searchParams.get("from") ?? "";
  const dateTo = url.searchParams.get("to") ?? "";
  const restaurant = url.searchParams.get("restaurant");
  if (!isDate(dateFrom) || !isDate(dateTo) || dateFrom > dateTo) {
    return NextResponse.json({ error: "SI001" }, { status: 400 });
  }

  const { data, error } = await supabase.rpc("admin_export_orders", {
    date_from: dateFrom,
    date_to: dateTo,
    restaurant_id: isUuid(restaurant) ? restaurant : null,
  });
  if (error || !Array.isArray(data)) {
    return NextResponse.json({ error: "SI001" }, { status: 400 });
  }

  const csv = ordersCsv(data as OrderCsvRow[]);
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

function isUuid(value: string | null): value is string {
  return Boolean(value && /^[0-9a-f-]{36}$/i.test(value));
}
