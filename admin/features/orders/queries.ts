import type { RestaurantOption } from "@/features/orders/order-filters";
import { codeInMessage } from "@/lib/format";
import { messageForCode } from "@/lib/errors";
import type { requireAdmin } from "@/lib/require-admin";

type OrderRow = {
  id: string;
  code: string;
  reserved_at: string;
  restaurant_id: string;
  restaurant_name: string;
  customer_name: string;
  item_count: number;
  total: string | number;
  commission_amount: string | number;
  status: string;
};

type OrderSearch = {
  page: number;
  page_size: number;
  total: number;
  rows: OrderRow[];
};

export async function listRestaurants(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
): Promise<RestaurantOption[]> {
  const { data } = await supabase.from("restaurants").select("id, name").order("name");
  return (data ?? []) as RestaurantOption[];
}

export async function listOrders(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  input: {
    query: string;
    status: string;
    dateFrom: string;
    dateTo: string;
    restaurantId: string;
    page: number;
  },
) {
  if (input.dateFrom && input.dateTo && input.dateFrom > input.dateTo) {
    return emptyOrders(input.page, null);
  }
  const { data, error } = await supabase.rpc("admin_search_orders", {
    q: input.query,
    date_from: input.dateFrom || null,
    date_to: input.dateTo || null,
    restaurant_id: input.restaurantId === "all" ? null : input.restaurantId,
    status: input.status === "all" ? null : input.status,
    page: input.page,
  });
  const result = (data ?? null) as OrderSearch | null;
  const rows = result?.rows ?? [];
  const total = result?.total ?? 0;
  const pageSize = result?.page_size ?? 25;
  const page = result?.page ?? input.page;
  return {
    rows,
    total,
    page,
    pageCount: Math.max(1, Math.ceil(total / pageSize)),
    from: total === 0 ? 0 : (page - 1) * pageSize + 1,
    to: Math.min((page - 1) * pageSize + rows.length, total),
    error: error ? messageForCode(codeInMessage(error.message)) : null,
  };
}

function emptyOrders(page: number, error: string | null) {
  return {
    rows: [] as OrderRow[],
    total: 0,
    page,
    pageCount: 1,
    from: 0,
    to: 0,
    error,
  };
}
