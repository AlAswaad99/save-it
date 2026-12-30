const statuses = ["all", "reserved", "collected", "cancelled", "expired"] as const;

export function orderHref({
  query,
  status,
  dateFrom,
  dateTo,
  restaurantId,
  page,
  orderId,
}: {
  query: string;
  status: string;
  dateFrom: string;
  dateTo: string;
  restaurantId: string;
  page: number;
  orderId?: string;
}): string {
  const params = new URLSearchParams();
  const trimmed = query.trim();
  if (trimmed) {
    params.set("q", trimmed);
  }
  if (dateFrom) {
    params.set("from", dateFrom);
  }
  if (dateTo) {
    params.set("to", dateTo);
  }
  if (restaurantId && restaurantId !== "all") {
    params.set("restaurant", restaurantId);
  }
  if (statuses.includes(status as (typeof statuses)[number]) && status !== "all") {
    params.set("status", status);
  }
  if (page > 1) {
    params.set("page", String(page));
  }
  if (orderId) {
    params.set("order", orderId);
  }
  const search = params.toString();
  return search ? `/orders?${search}` : "/orders";
}
