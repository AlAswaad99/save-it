import Link from "next/link";
import { SearchX } from "lucide-react";
import { customerHref } from "@/features/customers/customer-href";
import { CustomerFilters } from "@/features/customers/customer-filters";
import { Pager } from "@/components/pager";
import { StatusPill } from "@/components/status-pill";
import { codeInMessage, formatPhone } from "@/lib/format";
import { messageForCode } from "@/lib/errors";
import { requireAdmin } from "@/lib/require-admin";

export const instant = false;

type CustomerRow = {
  id: string;
  full_name: string | null;
  email: string | null;
  phone: string | null;
  status: "active" | "warned" | "suspended";
  order_count: number;
  noshow_count: number;
};

type CustomerSearch = {
  page: number;
  page_size: number;
  total: number;
  rows: CustomerRow[];
};

export default async function CustomersPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; status?: string; page?: string }>;
}) {
  const params = await searchParams;
  const query = (params.q ?? "").trim();
  const status =
    params.status === "active" || params.status === "warned" || params.status === "suspended"
      ? params.status
      : "all";
  const requestedPage = Number(params.page);
  const page = Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const { supabase } = await requireAdmin();
  const listed = await listCustomers(supabase, { query, status, page });

  return (
    <div>
      <h1 className="text-3xl font-semibold tracking-tight">Customers</h1>
      <div className="mt-6">
        <CustomerFilters query={query} status={status} />
      </div>
      <div className="mt-4 overflow-hidden rounded-[20px] border border-border bg-card">
        <table className="w-full text-left text-sm">
          <thead className="text-xs tracking-wide text-muted-foreground uppercase">
            <tr className="border-b border-border">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Email</th>
              <th className="px-4 py-3 font-medium">Phone</th>
              <th className="px-4 py-3 font-medium">Orders</th>
              <th className="px-4 py-3 font-medium">No-shows</th>
              <th className="px-4 py-3 font-medium">Status</th>
            </tr>
          </thead>
          <tbody>
            {listed.rows.map((customer) => (
              <tr key={customer.id} className="border-b border-border last:border-0">
                <td className="px-4 py-3 font-semibold">
                  <Link href={`/customers/${customer.id}`} className="hover:underline">
                    {customer.full_name?.trim() || "–"}
                  </Link>
                </td>
                <td className="px-4 py-3">{customer.email || "–"}</td>
                <td className="px-4 py-3">{formatPhone(customer.phone)}</td>
                <td className="px-4 py-3">{customer.order_count}</td>
                <td className="px-4 py-3">{customer.noshow_count}</td>
                <td className="px-4 py-3">
                  <StatusPill status={customer.status} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {listed.rows.length === 0 ? (
          <EmptyState query={query} status={status} />
        ) : (
          <Pager
            page={listed.page}
            pageCount={listed.pageCount}
            from={listed.from}
            to={listed.to}
            count={listed.total}
            hrefFor={(nextPage) => customerHref({ query, status, page: nextPage })}
          />
        )}
      </div>
      {listed.error ? <p className="mt-3 text-sm text-destructive">{listed.error}</p> : null}
    </div>
  );
}

async function listCustomers(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  input: { query: string; status: string; page: number },
) {
  const { data, error } = await supabase.rpc("admin_search_customers", {
    q: input.query,
    status: input.status === "all" ? null : input.status,
    page: input.page,
  });
  const result = (data ?? null) as CustomerSearch | null;
  const rows = result?.rows ?? [];
  const total = result?.total ?? 0;
  const pageSize = result?.page_size ?? 25;
  const page = result?.page ?? input.page;
  const pageCount = Math.max(1, Math.ceil(total / pageSize));
  return {
    rows,
    total,
    page,
    pageCount,
    from: total === 0 ? 0 : (page - 1) * pageSize + 1,
    to: Math.min((page - 1) * pageSize + rows.length, total),
    error: error ? messageForCode(codeInMessage(error.message)) : null,
  };
}

function EmptyState({ query, status }: { query: string; status: string }) {
  const filtered = query !== "" || status !== "all";
  return (
    <div className="flex flex-col items-center px-6 py-16 text-center">
      <span className="flex size-12 items-center justify-center rounded-full bg-accent text-accent-foreground">
        <SearchX className="size-5" aria-hidden />
      </span>
      <p className="mt-4 font-semibold">
        {query
          ? `No customers match “${query}”`
          : status !== "all"
            ? "No customers match this status."
            : "No customers yet."}
      </p>
      {filtered ? (
        <p className="mt-1 text-sm text-muted-foreground">
          Check the spelling or try another name, email or phone.
        </p>
      ) : null}
      {filtered ? (
        <Link
          href={customerHref({ query: "", status: "all", page: 1 })}
          className="mt-4 inline-flex h-10 items-center rounded-xl border border-border px-4 text-sm font-semibold"
        >
          Clear search
        </Link>
      ) : null}
    </div>
  );
}
