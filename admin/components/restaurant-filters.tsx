"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Search } from "lucide-react";

export function RestaurantFilters({
  query,
  status,
}: {
  query: string;
  status: string;
}) {
  return <FilterFields key={query} query={query} status={status} />;
}

function FilterFields({
  query,
  status,
}: {
  query: string;
  status: string;
}) {
  const router = useRouter();
  const [text, setText] = useState(query);

  useEffect(() => {
    if (text === query) {
      return;
    }
    const handle = window.setTimeout(() => {
      router.replace(restaurantHref({ query: text, status, page: 1 }));
    }, 300);
    return () => window.clearTimeout(handle);
  }, [text, query, status, router]);

  return (
    <div className="flex flex-wrap gap-3">
      <label className="relative block min-w-72 flex-1">
        <span className="sr-only">Search name, area or login email</span>
        <Search
          className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
          aria-hidden
        />
        <input
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder="Search name, area or login email"
          className="h-10 w-full rounded-xl border border-input bg-card pr-3 pl-9 text-sm outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
        />
      </label>
      <label className="sr-only" htmlFor="restaurant-status">
        Status
      </label>
      <select
        id="restaurant-status"
        value={status}
        onChange={(event) => {
          router.replace(restaurantHref({ query: text, status: event.target.value, page: 1 }));
        }}
        className="h-10 rounded-xl border border-input bg-card px-3 text-sm"
      >
        <option value="all">Status: All</option>
        <option value="active">Status: Active</option>
        <option value="suspended">Status: Suspended</option>
      </select>
    </div>
  );
}

export function restaurantHref({
  query,
  status,
  page,
}: {
  query: string;
  status: string;
  page: number;
}): string {
  const params = new URLSearchParams();
  const trimmed = query.trim();
  if (trimmed) {
    params.set("q", trimmed);
  }
  if (status === "active" || status === "suspended") {
    params.set("status", status);
  }
  if (page > 1) {
    params.set("page", String(page));
  }
  const search = params.toString();
  return search ? `/restaurants?${search}` : "/restaurants";
}
