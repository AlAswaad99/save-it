import type { ReactNode } from "react";
import Link from "next/link";
import { Lock, Plus, SearchX } from "lucide-react";
import { restaurantHref } from "@/features/restaurants/restaurant-href";
import { RestaurantFilters } from "@/features/restaurants/restaurant-filters";
import { requireAdmin } from "@/lib/require-admin";
import { RestaurantStatusAction } from "@/features/restaurants/restaurant-status-action";

export const instant = false;

const pageSize = 25;

type RestaurantRow = {
  id: string;
  name: string;
  phone: string | null;
  login_email: string;
  status: "active" | "suspended";
  areas: { name: string } | { name: string }[] | null;
};

export default async function RestaurantsPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; status?: string; page?: string }>;
}) {
  const params = await searchParams;
  const query = (params.q ?? "").trim();
  const status = params.status === "active" || params.status === "suspended" ? params.status : "all";
  const requestedPage = Number(params.page);
  const page = Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const { supabase } = await requireAdmin();
  const listed = await listRestaurants(supabase, { query, status, page });

  return (
    <div>
      <div className="flex items-center justify-between gap-4">
        <h1 className="text-3xl font-semibold tracking-tight">Restaurants</h1>
        <Link
          href="/restaurants/new"
          className="inline-flex h-10 items-center gap-1.5 rounded-xl bg-primary px-4 text-sm font-medium text-primary-foreground"
        >
          <Plus className="size-4" aria-hidden />
          Add restaurant
        </Link>
      </div>
      <div className="mt-6">
        <RestaurantFilters query={query} status={status} />
      </div>
      <div className="mt-4 overflow-hidden rounded-[20px] border border-border bg-card">
        <table className="w-full text-left text-sm">
          <thead className="text-xs tracking-wide text-muted-foreground uppercase">
            <tr className="border-b border-border">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Area</th>
              <th className="px-4 py-3 font-medium">Manager phone</th>
              <th className="px-4 py-3 font-medium">Manager email (login)</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium">Actions</th>
            </tr>
          </thead>
          <tbody>
            {listed.rows.map((restaurant) => (
              <tr key={restaurant.id} className="relative border-b border-border last:border-0">
                <td className="px-4 py-3 font-semibold">
                  <Link
                    href={`/restaurants/${restaurant.id}`}
                    className="hover:underline after:absolute after:inset-0 focus-visible:after:outline-2 focus-visible:after:-outline-offset-2 focus-visible:after:outline-primary"
                  >
                    {restaurant.name}
                  </Link>
                </td>
                <td className="px-4 py-3">{areaName(restaurant.areas)}</td>
                <td className="px-4 py-3">{formatPhone(restaurant.phone)}</td>
                <td className="px-4 py-3">{restaurant.login_email}</td>
                <td className="px-4 py-3">
                  <RestaurantStatus status={restaurant.status} />
                </td>
                <td className="px-4 py-3">
                  <span className="relative z-10 flex gap-4">
                    <Link href={`/restaurants/${restaurant.id}`} className="font-semibold text-primary">
                      Edit
                    </Link>
                    <RestaurantStatusAction id={restaurant.id} name={restaurant.name} status={restaurant.status} />
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {listed.rows.length === 0 ? (
          <EmptyState query={query} status={status} />
        ) : (
          <Pagination
            page={page}
            pageCount={listed.pageCount}
            from={listed.from}
            to={listed.to}
            count={listed.count}
            query={query}
            status={status}
          />
        )}
      </div>
      {listed.error ? <p className="mt-3 text-sm text-destructive">{listed.error}</p> : null}
    </div>
  );
}

async function listRestaurants(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  input: { query: string; status: string; page: number },
) {
  const term = input.query.replace(/[%_"\\(),]/g, " ").replace(/\s+/g, " ").trim();
  let areaIds: number[] = [];
  if (term) {
    const areas = await supabase.from("areas").select("id").ilike("name", `%${term}%`);
    areaIds = (areas.data ?? []).map((area) => area.id);
  }

  let request = supabase
    .from("restaurants")
    .select("id, name, phone, login_email, status, areas(name)", { count: "exact" })
    .order("name", { ascending: true });

  if (input.status === "active" || input.status === "suspended") {
    request = request.eq("status", input.status);
  }
  if (term) {
    const quoted = `"%${term}%"`;
    const parts = [`name.ilike.${quoted}`, `login_email.ilike.${quoted}`];
    if (areaIds.length > 0) {
      parts.push(`area_id.in.(${areaIds.join(",")})`);
    }
    request = request.or(parts.join(","));
  }

  const fromIndex = (input.page - 1) * pageSize;
  const { data, error, count } = await request.range(fromIndex, fromIndex + pageSize - 1);
  const total = count ?? 0;
  const pageCount = Math.max(1, Math.ceil(total / pageSize));
  const rows = (data ?? []) as RestaurantRow[];
  return {
    rows,
    count: total,
    pageCount,
    from: total === 0 ? 0 : fromIndex + 1,
    to: Math.min(fromIndex + rows.length, total),
    error: error?.message ?? null,
  };
}

function areaName(area: RestaurantRow["areas"]): string {
  if (!area) {
    return "–";
  }
  if (Array.isArray(area)) {
    return area[0]?.name ?? "–";
  }
  return area.name;
}

function formatPhone(phone: string | null): string {
  if (!phone) {
    return "–";
  }
  if (phone.startsWith("+971") && phone.length > 4) {
    return `+971 ${phone.slice(4)}`;
  }
  return phone;
}

function RestaurantStatus({ status }: { status: RestaurantRow["status"] }) {
  if (status === "suspended") {
    return (
      <span className="inline-flex items-center gap-1 rounded-full bg-[#fbe7ea] px-2.5 py-1 text-xs font-semibold tracking-wide text-[#b4233c]">
        <Lock className="size-3" aria-hidden />
        Suspended
      </span>
    );
  }
  return (
    <span className="inline-flex rounded-full bg-[#e4f0e2] px-2.5 py-1 text-xs font-semibold tracking-wide text-[#2e6b3a]">
      Active
    </span>
  );
}

function EmptyState({ query, status }: { query: string; status: string }) {
  const filtered = query !== "" || status !== "all";
  return (
    <div className="flex flex-col items-center px-6 py-16 text-center">
      <span className="flex size-12 items-center justify-center rounded-full bg-accent text-accent-foreground">
        <SearchX className="size-5" aria-hidden />
      </span>
      <p className="mt-4 font-semibold">
        {query ? `No restaurants match “${query}”` : status !== "all" ? "No restaurants match this status." : "No restaurants yet."}
      </p>
      {filtered ? (
        <p className="mt-1 text-sm text-muted-foreground">
          Check the spelling or try another name, area or email.
        </p>
      ) : null}
      {filtered ? (
        <Link
          href={restaurantHref({ query: "", status: "all", page: 1 })}
          className="mt-4 inline-flex h-10 items-center rounded-xl border border-border px-4 text-sm font-semibold"
        >
          Clear search
        </Link>
      ) : null}
    </div>
  );
}

function Pagination({
  page,
  pageCount,
  from,
  to,
  count,
  query,
  status,
}: {
  page: number;
  pageCount: number;
  from: number;
  to: number;
  count: number;
  query: string;
  status: string;
}) {
  const pages = pageWindow(page, pageCount);
  return (
    <div className="flex items-center justify-between gap-4 border-t border-border px-4 py-3 text-sm">
      <p className="text-muted-foreground">
        Showing {from} to {to} of {count}
      </p>
      <nav aria-label="Pagination" className="flex items-center gap-1">
        <PageLink
          href={restaurantHref({ query, status, page: page - 1 })}
          label="Previous page"
          disabled={page <= 1}
        >
          ‹
        </PageLink>
        {pages.map((item, index) =>
          item === "gap" ? (
            <span key={`gap-${index}`} className="px-2 text-muted-foreground">
              …
            </span>
          ) : (
            <PageLink
              key={item}
              href={restaurantHref({ query, status, page: item })}
              label={`Page ${item}`}
              current={item === page}
            >
              {item}
            </PageLink>
          ),
        )}
        <PageLink
          href={restaurantHref({ query, status, page: page + 1 })}
          label="Next page"
          disabled={page >= pageCount}
        >
          ›
        </PageLink>
      </nav>
    </div>
  );
}

function PageLink({
  href,
  label,
  disabled,
  current,
  children,
}: {
  href: string;
  label: string;
  disabled?: boolean;
  current?: boolean;
  children: ReactNode;
}) {
  if (disabled) {
    return (
      <span aria-disabled="true" className="inline-flex size-9 items-center justify-center rounded-lg text-muted-foreground">
        {children}
      </span>
    );
  }
  return (
    <Link
      href={href}
      aria-label={label}
      aria-current={current ? "page" : undefined}
      className={
        current
          ? "inline-flex size-9 items-center justify-center rounded-lg bg-primary font-semibold text-primary-foreground"
          : "inline-flex size-9 items-center justify-center rounded-lg hover:bg-accent"
      }
    >
      {children}
    </Link>
  );
}

function pageWindow(page: number, pageCount: number): Array<number | "gap"> {
  if (pageCount <= 7) {
    return Array.from({ length: pageCount }, (_, index) => index + 1);
  }
  const items: Array<number | "gap"> = [1];
  const start = Math.max(2, page - 1);
  const end = Math.min(pageCount - 1, page + 1);
  if (start > 2) {
    items.push("gap");
  }
  for (let number = start; number <= end; number += 1) {
    items.push(number);
  }
  if (end < pageCount - 1) {
    items.push("gap");
  }
  items.push(pageCount);
  return items;
}
