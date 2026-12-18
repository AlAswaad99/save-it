"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { Search } from "lucide-react";

const statuses = ["all", "active", "warned", "suspended"] as const;

export function CustomerFilters({ query, status }: { query: string; status: string }) {
  return <FilterFields key={`${query}:${status}`} query={query} status={status} />;
}

function FilterFields({ query, status }: { query: string; status: string }) {
  const router = useRouter();
  const [text, setText] = useState(query);

  useEffect(() => {
    if (text === query) {
      return;
    }
    const handle = window.setTimeout(() => {
      router.replace(customerHref({ query: text, status, page: 1 }));
    }, 300);
    return () => window.clearTimeout(handle);
  }, [text, query, status, router]);

  return (
    <div className="flex flex-wrap gap-3">
      <label className="relative block min-w-72 flex-1">
        <span className="sr-only">Search name, email or phone</span>
        <Search
          className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground"
          aria-hidden
        />
        <input
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder="Search name, email or phone"
          className="h-10 w-full rounded-xl border border-input bg-card pr-3 pl-9 text-sm outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
        />
      </label>
      <label className="sr-only" htmlFor="customer-status">
        Status
      </label>
      <select
        id="customer-status"
        value={status}
        onChange={(event) => {
          router.replace(customerHref({ query: text, status: event.target.value, page: 1 }));
        }}
        className="h-10 rounded-xl border border-input bg-card px-3 text-sm"
      >
        <option value="all">Status: All</option>
        <option value="active">Status: Active</option>
        <option value="warned">Status: Warned</option>
        <option value="suspended">Status: Suspended</option>
      </select>
    </div>
  );
}

export function customerHref({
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
  if (statuses.includes(status as (typeof statuses)[number]) && status !== "all") {
    params.set("status", status);
  }
  if (page > 1) {
    params.set("page", String(page));
  }
  const search = params.toString();
  return search ? `/customers?${search}` : "/customers";
}
