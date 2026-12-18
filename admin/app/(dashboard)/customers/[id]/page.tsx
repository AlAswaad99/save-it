import { isUuid } from "@/lib/validation";
import Link from "next/link";
import { notFound } from "next/navigation";
import { CustomerStatusButton } from "@/features/customers/customer-status-button";
import { StatusPill } from "@/components/status-pill";
import { formatAed, formatDate, formatDateTime, formatPhone } from "@/lib/format";
import { requireAdmin } from "@/lib/require-admin";

export const instant = false;

type CustomerStatus = "active" | "warned" | "suspended";

type ProfileRow = {
  id: string;
  full_name: string | null;
  email: string | null;
  phone: string | null;
  status: CustomerStatus;
  created_at: string;
  terms_accepted_at: string | null;
  status_changed_at: string | null;
  suspension_lifted_at: string | null;
};

type HistoryRow = {
  id: string;
  code: string;
  reserved_at: string;
  total: string | number;
  status: string;
  restaurants: { name: string } | { name: string }[] | null;
};

export default async function CustomerDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = await params;
  if (!isUuid(id)) {
    notFound();
  }

  const { supabase } = await requireAdmin();
  const { data: profile } = await supabase
    .from("profiles")
    .select(
      "id, full_name, email, phone, status, created_at, terms_accepted_at, status_changed_at, suspension_lifted_at",
    )
    .eq("id", id)
    .eq("role", "customer")
    .maybeSingle();

  if (!profile) {
    notFound();
  }

  const customer = profile as ProfileRow;
  const periodDays = await suspendPeriodDays(supabase);
  const [counts, noshowCount, history, adminSuspended] = await Promise.all([
    orderCounts(supabase, id),
    periodDays === null ? Promise.resolve(null) : noshowCountFor(supabase, customer, periodDays),
    orderHistory(supabase, id),
    suspendedByAdmin(supabase, customer),
  ]);
  const name = customer.full_name?.trim() || "This customer";

  return (
    <div>
      <p className="text-sm text-muted-foreground">
        <Link href="/customers" className="hover:underline">
          Customers
        </Link>
        {" / "}
        {name}
      </p>
      <div className="mt-2 flex items-start justify-between gap-4">
        <div className="flex flex-wrap items-center gap-3">
          <h1 className="text-3xl font-semibold tracking-tight">{name}</h1>
          <StatusPill status={customer.status} />
        </div>
        <CustomerStatusButton userId={customer.id} name={name} status={customer.status} />
      </div>

      <div className="mt-6 grid gap-4 lg:grid-cols-3">
        <section className="rounded-[20px] border border-border bg-card p-5">
          <h2 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Profile
          </h2>
          <p className="mt-3 text-sm">{customer.email || "–"}</p>
          <p className="mt-1 text-sm">{formatPhone(customer.phone)}</p>
          <p className="mt-3 text-sm text-muted-foreground">
            Joined {formatDate(customer.created_at)}
            {customer.terms_accepted_at
              ? ` · Terms accepted ${formatDate(customer.terms_accepted_at)}`
              : ""}
          </p>
        </section>
        <section className="rounded-[20px] border border-border bg-card p-5">
          <h2 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            {periodDays === null ? "No-shows" : `No-shows (last ${periodDays} days)`}
          </h2>
          <p className="mt-3 text-3xl font-semibold">{noshowCount ?? "–"}</p>
          <StatusLine
            status={customer.status}
            changedAt={customer.status_changed_at}
            byAdmin={adminSuspended}
          />
        </section>
        <section className="rounded-[20px] border border-border bg-card p-5">
          <h2 className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Orders
          </h2>
          <p className="mt-3 text-3xl font-semibold">{counts.total}</p>
          <p className="mt-2 text-sm text-muted-foreground">
            {counts.collected} collected · {counts.cancelled} cancelled · {counts.expired} expired
            {counts.reserved > 0 ? ` · ${counts.reserved} reserved` : ""}
          </p>
        </section>
      </div>

      <h2 className="mt-8 text-lg font-semibold">Order history</h2>
      <div className="mt-3 overflow-hidden rounded-[20px] border border-border bg-card">
        <table className="w-full text-left text-sm">
          <thead className="text-xs tracking-wide text-muted-foreground uppercase">
            <tr className="border-b border-border">
              <th className="px-4 py-3 font-medium">Code</th>
              <th className="px-4 py-3 font-medium">Date</th>
              <th className="px-4 py-3 font-medium">Restaurant</th>
              <th className="px-4 py-3 font-medium">Total</th>
              <th className="px-4 py-3 font-medium">Status</th>
            </tr>
          </thead>
          <tbody>
            {history.map((order) => (
              <tr key={order.id} className="border-b border-border last:border-0">
                <td className="px-4 py-3 font-semibold tracking-wide">{order.code}</td>
                <td className="px-4 py-3">{formatDateTime(order.reserved_at)}</td>
                <td className="px-4 py-3">{restaurantName(order.restaurants)}</td>
                <td className="px-4 py-3">{formatAed(order.total)}</td>
                <td className="px-4 py-3">
                  <StatusPill status={order.status} />
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {history.length === 0 ? (
          <p className="px-4 py-8 text-center text-sm text-muted-foreground">No orders yet.</p>
        ) : null}
      </div>
    </div>
  );
}

function StatusLine({
  status,
  changedAt,
  byAdmin,
}: {
  status: CustomerStatus;
  changedAt: string | null;
  byAdmin: boolean;
}) {
  if (!changedAt || status === "active") {
    return null;
  }
  const when = formatDate(changedAt);
  const text =
    status === "warned"
      ? `Warned ${when}`
      : byAdmin
        ? `Suspended ${when}`
        : `Suspended automatically ${when}`;
  return <p className="mt-2 text-sm text-muted-foreground">{text}</p>;
}

async function suspendPeriodDays(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
) {
  const { data } = await supabase
    .from("app_settings")
    .select("value")
    .eq("key", "noshow_suspend_period_days")
    .maybeSingle();
  const value = Number(data?.value);
  return Number.isInteger(value) && value > 0 ? value : null;
}

async function orderCounts(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  customerId: string,
) {
  const statuses = ["reserved", "collected", "cancelled", "expired"] as const;
  const counts = await Promise.all(
    statuses.map(async (status) => {
      const { count } = await supabase
        .from("orders")
        .select("id", { count: "exact", head: true })
        .eq("customer_id", customerId)
        .eq("status", status);
      return [status, count ?? 0] as const;
    }),
  );
  const byStatus = Object.fromEntries(counts) as Record<(typeof statuses)[number], number>;
  return {
    ...byStatus,
    total: counts.reduce((sum, [, count]) => sum + count, 0),
  };
}

async function noshowCountFor(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  customer: ProfileRow,
  periodDays: number,
) {
  const start = new Date(Date.now() - periodDays * 24 * 60 * 60 * 1000).toISOString();
  let request = supabase
    .from("orders")
    .select("id", { count: "exact", head: true })
    .eq("customer_id", customer.id)
    .eq("status", "expired")
    .gte("expired_at", start);
  if (customer.suspension_lifted_at) {
    request = request.gt("expired_at", customer.suspension_lifted_at);
  }
  const { count } = await request;
  return count ?? 0;
}

async function orderHistory(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  customerId: string,
) {
  const { data } = await supabase
    .from("orders")
    .select("id, code, reserved_at, total, status, restaurants(name)")
    .eq("customer_id", customerId)
    .order("reserved_at", { ascending: false })
    .limit(50);
  return (data ?? []) as HistoryRow[];
}

async function suspendedByAdmin(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  customer: ProfileRow,
) {
  if (customer.status !== "suspended" || !customer.status_changed_at) {
    return false;
  }
  const { data } = await supabase
    .from("audit_log")
    .select("created_at, detail")
    .eq("action", "set_customer_status")
    .eq("target_id", customer.id)
    .order("created_at", { ascending: false })
    .limit(10);
  const changed = new Date(customer.status_changed_at).getTime();
  return (data ?? []).some((row) => {
    const detail = row.detail as { action?: string } | null;
    if (detail?.action !== "suspend") {
      return false;
    }
    return Math.abs(new Date(row.created_at).getTime() - changed) < 5000;
  });
}

function restaurantName(restaurant: HistoryRow["restaurants"]): string {
  if (!restaurant) {
    return "–";
  }
  if (Array.isArray(restaurant)) {
    return restaurant[0]?.name ?? "–";
  }
  return restaurant.name;
}
