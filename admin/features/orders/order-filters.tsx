"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Search } from "lucide-react";

const statuses = ["all", "reserved", "collected", "cancelled", "expired"] as const;

export type RestaurantOption = { id: string; name: string };

export function OrderFilters({
  query,
  status,
  dateFrom,
  dateTo,
  restaurantId,
  restaurants,
}: {
  query: string;
  status: string;
  dateFrom: string;
  dateTo: string;
  restaurantId: string;
  restaurants: RestaurantOption[];
}) {
  return (
    <FilterFields
      key={`${query}:${status}:${dateFrom}:${dateTo}:${restaurantId}`}
      query={query}
      status={status}
      dateFrom={dateFrom}
      dateTo={dateTo}
      restaurantId={restaurantId}
      restaurants={restaurants}
    />
  );
}

function FilterFields({
  query,
  status,
  dateFrom,
  dateTo,
  restaurantId,
  restaurants,
}: {
  query: string;
  status: string;
  dateFrom: string;
  dateTo: string;
  restaurantId: string;
  restaurants: RestaurantOption[];
}) {
  const router = useRouter();
  const [text, setText] = useState(query);

  useEffect(() => {
    if (text === query) {
      return;
    }
    const handle = window.setTimeout(() => {
      router.replace(orderHref({ query: text, status, dateFrom, dateTo, restaurantId, page: 1 }));
    }, 300);
    return () => window.clearTimeout(handle);
  }, [text, query, status, dateFrom, dateTo, restaurantId, router]);

  function apply(next: { status?: string; dateFrom?: string; dateTo?: string; restaurantId?: string }) {
    router.replace(
      orderHref({
        query: text,
        status: next.status ?? status,
        dateFrom: next.dateFrom ?? dateFrom,
        dateTo: next.dateTo ?? dateTo,
        restaurantId: next.restaurantId ?? restaurantId,
        page: 1,
      }),
    );
  }

  return (
    <div className="flex flex-wrap gap-3">
      <label className="relative block min-w-72 flex-1">
        <span className="sr-only">Search code, customer name, email or phone</span>
        <Search
          className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
          aria-hidden
        />
        <input
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder="Search code, customer name, email or phone"
          className="h-10 w-full rounded-xl border border-input bg-card pr-3 pl-9 text-sm outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
        />
      </label>
      <label className="sr-only" htmlFor="order-from">
        From
      </label>
      <input
        id="order-from"
        type="date"
        value={dateFrom}
        onChange={(event) => apply({ dateFrom: event.target.value })}
        className="h-10 rounded-xl border border-input bg-card px-3 text-sm"
      />
      <label className="sr-only" htmlFor="order-to">
        To
      </label>
      <input
        id="order-to"
        type="date"
        value={dateTo}
        onChange={(event) => apply({ dateTo: event.target.value })}
        className="h-10 rounded-xl border border-input bg-card px-3 text-sm"
      />
      <label className="sr-only" htmlFor="order-restaurant">
        Restaurant
      </label>
      <select
        id="order-restaurant"
        value={restaurantId}
        onChange={(event) => apply({ restaurantId: event.target.value })}
        className="h-10 max-w-56 rounded-xl border border-input bg-card px-3 text-sm"
      >
        <option value="all">All restaurants</option>
        {restaurants.map((restaurant) => (
          <option key={restaurant.id} value={restaurant.id}>
            {restaurant.name}
          </option>
        ))}
      </select>
      <label className="sr-only" htmlFor="order-status">
        Status
      </label>
      <select
        id="order-status"
        value={status}
        onChange={(event) => apply({ status: event.target.value })}
        className="h-10 rounded-xl border border-input bg-card px-3 text-sm"
      >
        <option value="all">All statuses</option>
        <option value="reserved">Reserved</option>
        <option value="collected">Collected</option>
        <option value="cancelled">Cancelled</option>
        <option value="expired">Expired</option>
      </select>
    </div>
  );
}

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
