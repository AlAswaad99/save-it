import Link from "next/link";
import { SearchX } from "lucide-react";
import { ExportOrdersButton } from "@/features/orders/export-orders-button";
import { orderHref } from "@/features/orders/order-href";
import { OrderFilters } from "@/features/orders/order-filters";
import { OrderPanel } from "@/features/orders/order-panel";
import { Pager } from "@/components/pager";
import { StatusPill } from "@/components/status-pill";
import { formatAed, formatDateTime } from "@/lib/format";
import { isDate, isUuid } from "@/lib/validation";
import { listOrders, listRestaurants } from "@/features/orders/queries";
import { requireAdmin } from "@/lib/require-admin";

export const instant = false;

const orderStatuses = ["reserved", "collected", "cancelled", "expired"] as const;

export default async function OrdersPage({
  searchParams,
}: {
  searchParams: Promise<{
    q?: string;
    status?: string;
    from?: string;
    to?: string;
    restaurant?: string;
    page?: string;
    order?: string;
  }>;
}) {
  const params = await searchParams;
  const query = (params.q ?? "").trim();
  const status = orderStatuses.includes(params.status as (typeof orderStatuses)[number])
    ? params.status ?? "all"
    : "all";
  const dateFrom = isDate(params.from) ? params.from : "";
  const dateTo = isDate(params.to) ? params.to : "";
  const restaurantId = isUuid(params.restaurant) ? params.restaurant : "all";
  const requestedPage = Number(params.page);
  const page = Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const orderId = params.order ?? "";
  const { supabase } = await requireAdmin();
  const restaurants = await listRestaurants(supabase);
  const knownRestaurant = restaurantId === "all" || restaurants.some((item) => item.id === restaurantId);
  const listed = await listOrders(supabase, {
    query,
    status,
    dateFrom,
    dateTo,
    restaurantId: knownRestaurant ? restaurantId : "all",
    page,
  });
  const filters = {
    query,
    status,
    dateFrom,
    dateTo,
    restaurantId: knownRestaurant ? restaurantId : "all",
  };

  return (
    <div>
      <div className="flex items-center justify-between gap-4">
        <h1 className="text-3xl font-semibold tracking-tight">Orders</h1>
        <ExportOrdersButton
          restaurants={restaurants}
          dateFrom={dateFrom}
          dateTo={dateTo}
          restaurantId={filters.restaurantId}
        />
      </div>
      <div className="mt-6">
        <OrderFilters restaurants={restaurants} {...filters} />
      </div>
      {dateFrom && dateTo && dateFrom > dateTo ? (
        <p className="mt-3 text-sm text-destructive">The end date is before the start date.</p>
      ) : null}
      <div className="mt-4 overflow-hidden rounded-[20px] border border-border bg-card">
        <table className="w-full text-left text-sm">
          <thead className="text-xs tracking-wide text-muted-foreground uppercase">
            <tr className="border-b border-border">
              <th className="px-4 py-3 font-medium">Code</th>
              <th className="px-4 py-3 font-medium">Date</th>
              <th className="px-4 py-3 font-medium">Restaurant</th>
              <th className="px-4 py-3 font-medium">Customer</th>
              <th className="px-4 py-3 font-medium">Items</th>
              <th className="px-4 py-3 font-medium">Total</th>
              <th className="px-4 py-3 font-medium">Commission</th>
              <th className="px-4 py-3 font-medium">Status</th>
            </tr>
          </thead>
          <tbody>
            {listed.rows.map((order) => (
              <tr key={order.id} className="border-b border-border last:border-0">
                <td className="px-4 py-3 font-semibold tracking-wide">
                  <Link
                    href={orderHref({ ...filters, page, orderId: order.id })}
                    className="hover:underline"
                  >
                    {order.code.trim()}
                  </Link>
                </td>
                <td className="px-4 py-3">{formatDateTime(order.reserved_at)}</td>
                <td className="px-4 py-3">{order.restaurant_name}</td>
                <td className="px-4 py-3">{order.customer_name}</td>
                <td className="px-4 py-3">{order.item_count}</td>
                <td className="px-4 py-3">{formatAed(order.total)}</td>
                <td className="px-4 py-3">
                  {order.status === "collected" ? formatAed(order.commission_amount) : "–"}
                </td>
                <td className="px-4 py-3">
                  <StatusPill status={order.status} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {listed.rows.length === 0 ? (
          <EmptyState filtered={query !== "" || status !== "all" || dateFrom !== "" || dateTo !== "" || filters.restaurantId !== "all"} query={query} />
        ) : (
          <Pager
            page={listed.page}
            pageCount={listed.pageCount}
            from={listed.from}
            to={listed.to}
            count={listed.total}
            hrefFor={(nextPage) => orderHref({ ...filters, page: nextPage, orderId })}
          />
        )}
      </div>
      {listed.error ? <p className="mt-3 text-sm text-destructive">{listed.error}</p> : null}
      {orderId ? (
        <OrderPanel orderId={orderId} closeHref={orderHref({ ...filters, page })} />
      ) : null}
    </div>
  );
}

function EmptyState({ filtered, query }: { filtered: boolean; query: string }) {
  return (
    <div className="flex flex-col items-center px-6 py-16 text-center">
      <span className="flex size-12 items-center justify-center rounded-full bg-accent text-accent-foreground">
        <SearchX className="size-5" aria-hidden />
      </span>
      <p className="mt-4 font-semibold">
        {query ? `No orders match “${query}”` : filtered ? "No orders match these filters." : "No orders yet."}
      </p>
      {filtered ? (
        <p className="mt-1 text-sm text-muted-foreground">
          Check the code, name, email or phone, or widen the dates.
        </p>
      ) : null}
      {filtered ? (
        <Link
          href="/orders"
          className="mt-4 inline-flex h-10 items-center rounded-xl border border-border px-4 text-sm font-semibold"
        >
          Clear search
        </Link>
      ) : null}
    </div>
  );
}
