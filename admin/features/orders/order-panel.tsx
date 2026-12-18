import Link from "next/link";
import { X } from "lucide-react";
import { CancelOrderForm } from "@/features/orders/cancel-order-form";
import { StatusPill } from "@/components/status-pill";
import { formatAed, formatDateTime, formatPhone, formatWindow } from "@/lib/format";
import { requireAdmin } from "@/lib/require-admin";

const reasonLabels: Record<string, string> = {
  sold_out: "Sold out",
  closing_early: "Closing early",
  customer_request: "Customer request",
  other: "Other",
};

type OrderDetail = {
  id: string;
  code: string;
  status: string;
  customer_name: string;
  customer_id: string | null;
  total: string | number;
  commission_amount: string | number;
  reserved_at: string;
  collected_at: string | null;
  cancelled_at: string | null;
  expired_at: string | null;
  cancel_reason: string | null;
  cancel_note: string | null;
  restaurants: { name: string } | { name: string }[] | null;
  pickup_windows: { starts_at: string; ends_at: string } | { starts_at: string; ends_at: string }[] | null;
  order_items: Array<{
    name: string;
    quantity: number;
    unit_price: string | number;
    line_total: string | number;
  }>;
};

export async function OrderPanel({
  orderId,
  closeHref,
}: {
  orderId: string;
  closeHref: string;
}) {
  const valid = /^[0-9a-f-]{36}$/i.test(orderId);
  const { supabase } = await requireAdmin();
  const order = valid ? await loadOrder(supabase, orderId) : null;
  const profile = order?.customer_id ? await loadProfile(supabase, order.customer_id) : null;
  const includeVat = order ? await pricesIncludeVat(supabase) : false;

  return (
    <>
      <Link href={closeHref} className="fixed inset-0 z-30 bg-[#1c1b19]/48" aria-label="Close order" />
      <aside className="fixed top-0 right-0 z-40 flex h-screen w-[min(440px,100vw)] flex-col overflow-y-auto bg-card px-6 py-5 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
        <div className="flex items-start justify-between gap-3">
          <div className="flex flex-wrap items-center gap-2">
            <h2 className="text-xl font-semibold">{order ? `Order ${order.code}` : "Order"}</h2>
            {order ? <StatusPill status={order.status} /> : null}
          </div>
          <Link
            href={closeHref}
            aria-label="Close"
            className="inline-flex size-9 items-center justify-center rounded-lg hover:bg-accent"
          >
            <X className="size-4" aria-hidden />
          </Link>
        </div>
        {order ? (
          <OrderBody order={order} profile={profile} includeVat={includeVat} />
        ) : (
          <p className="mt-6 text-sm text-muted-foreground">That order could not be found.</p>
        )}
      </aside>
    </>
  );
}

function OrderBody({
  order,
  profile,
  includeVat,
}: {
  order: OrderDetail;
  profile: { full_name: string | null; email: string | null; phone: string | null } | null;
  includeVat: boolean;
}) {
  const restaurant = one(order.restaurants)?.name ?? "–";
  const window = one(order.pickup_windows);
  const displayName = profile?.full_name?.trim() || order.customer_name;
  const collected = order.status === "collected";

  return (
    <div className="mt-6 text-sm">
      <div className="grid grid-cols-2 gap-4">
        <div>
          <p className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Restaurant
          </p>
          <p className="mt-1 font-semibold">{restaurant}</p>
        </div>
        <div>
          <p className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Pickup window
          </p>
          <p className="mt-1">
            {window ? formatWindow(window.starts_at, window.ends_at) : "–"}
          </p>
        </div>
        <div>
          <p className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Customer
          </p>
          <p className="mt-1 font-semibold">{displayName}</p>
          {profile?.email ? <p className="text-muted-foreground">{profile.email}</p> : null}
          {profile?.phone ? <p className="text-muted-foreground">{formatPhone(profile.phone)}</p> : null}
        </div>
        <div>
          <p className="text-xs font-semibold tracking-wide text-muted-foreground uppercase">
            Total · commission
          </p>
          <p className="mt-1 font-semibold">
            {formatAed(order.total)}
            {includeVat ? " incl. VAT" : ""}
          </p>
          <p className="text-muted-foreground">
            {collected ? `Commission ${formatAed(order.commission_amount)}` : "Commission recorded when collected"}
          </p>
        </div>
      </div>

      <h3 className="mt-6 text-xs font-semibold tracking-wide text-muted-foreground uppercase">Items</h3>
      <ul className="mt-2 divide-y divide-border">
        {order.order_items.map((item) => (
          <li key={item.name} className="flex items-start justify-between gap-3 py-2">
            <span>
              {item.name} × {item.quantity}{" "}
              <span className="text-muted-foreground">({formatAed(item.unit_price)} each)</span>
            </span>
            <span className="font-semibold">{formatAed(item.line_total)}</span>
          </li>
        ))}
      </ul>

      <h3 className="mt-6 text-xs font-semibold tracking-wide text-muted-foreground uppercase">
        Timeline
      </h3>
      <ol className="mt-3 space-y-3">
        <li>
          <p className="font-semibold">Reserved</p>
          <p className="text-muted-foreground">{formatDateTime(order.reserved_at)}</p>
        </li>
        <TimelineEnd order={order} windowEnd={window?.ends_at ?? null} />
      </ol>

      {order.status === "reserved" ? <CancelOrderForm orderId={order.id} /> : null}
    </div>
  );
}

function TimelineEnd({ order, windowEnd }: { order: OrderDetail; windowEnd: string | null }) {
  if (order.status === "collected" && order.collected_at) {
    return (
      <li>
        <p className="font-semibold">Collected</p>
        <p className="text-muted-foreground">{formatDateTime(order.collected_at)}</p>
      </li>
    );
  }
  if (order.status === "cancelled" && order.cancelled_at) {
    const reason = order.cancel_reason ? reasonLabels[order.cancel_reason] ?? order.cancel_reason : "";
    return (
      <li>
        <p className="font-semibold">Cancelled</p>
        <p className="text-muted-foreground">
          {formatDateTime(order.cancelled_at)}
          {reason ? ` · ${reason}` : ""}
          {order.cancel_note ? ` · ${order.cancel_note}` : ""}
        </p>
      </li>
    );
  }
  if (order.status === "expired" && order.expired_at) {
    return (
      <li>
        <p className="font-semibold">Expired</p>
        <p className="text-muted-foreground">{formatDateTime(order.expired_at)}</p>
      </li>
    );
  }
  return (
    <li>
      <p className="font-semibold text-muted-foreground">Collected, cancelled or expired</p>
      <p className="text-muted-foreground">
        Pending{windowEnd ? ` · window closes ${formatDateTime(windowEnd)}` : ""}
      </p>
    </li>
  );
}

async function loadOrder(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  orderId: string,
) {
  const { data } = await supabase
    .from("orders")
    .select(
      "id, code, status, customer_name, customer_id, total, commission_amount, reserved_at, collected_at, cancelled_at, expired_at, cancel_reason, cancel_note, restaurants(name), pickup_windows(starts_at, ends_at), order_items(name, quantity, unit_price, line_total)",
    )
    .eq("id", orderId)
    .maybeSingle();
  return (data ?? null) as OrderDetail | null;
}

async function loadProfile(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
  customerId: string,
) {
  const { data } = await supabase
    .from("profiles")
    .select("full_name, email, phone")
    .eq("id", customerId)
    .maybeSingle();
  if (!data) {
    return null;
  }
  return {
    full_name: data.full_name as string | null,
    email: data.email as string | null,
    phone: data.phone as string | null,
  };
}

async function pricesIncludeVat(
  supabase: Awaited<ReturnType<typeof requireAdmin>>["supabase"],
) {
  const { data } = await supabase
    .from("app_settings")
    .select("value")
    .eq("key", "prices_include_vat")
    .maybeSingle();
  return data?.value === true;
}

function one<T>(value: T | T[] | null): T | null {
  if (!value) {
    return null;
  }
  return Array.isArray(value) ? value[0] ?? null : value;
}
