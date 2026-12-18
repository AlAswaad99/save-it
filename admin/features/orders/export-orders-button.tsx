"use client";

import { useState } from "react";
import { Dialog } from "@base-ui/react/dialog";
import { Download } from "lucide-react";
import type { RestaurantOption } from "@/features/orders/order-filters";

export function ExportOrdersButton({
  restaurants,
  dateFrom,
  dateTo,
  restaurantId,
}: {
  restaurants: RestaurantOption[];
  dateFrom: string;
  dateTo: string;
  restaurantId: string;
}) {
  const [open, setOpen] = useState(false);
  const [from, setFrom] = useState(dateFrom);
  const [to, setTo] = useState(dateTo);
  const [scope, setScope] = useState(restaurantId === "all" ? "all" : "one");
  const [restaurant, setRestaurant] = useState(restaurantId === "all" ? "" : restaurantId);
  const datesReady = Boolean(from && to && from <= to);
  const restaurantReady = scope === "all" || restaurant !== "";
  const params = new URLSearchParams({ from, to });
  if (scope === "one" && restaurant) {
    params.set("restaurant", restaurant);
  }
  const exportHref = `/api/export/orders?${params.toString()}`;

  return (
    <Dialog.Root open={open} onOpenChange={setOpen}>
      <Dialog.Trigger className="inline-flex h-10 items-center gap-1.5 rounded-xl border border-border bg-card px-4 text-sm font-semibold">
        <Download className="size-4" aria-hidden />
        Export CSV
      </Dialog.Trigger>
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(520px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">Export orders (CSV)</Dialog.Title>
          <div className="mt-4 grid grid-cols-2 gap-3">
            <label className="text-sm">
              From
              <input
                type="date"
                value={from}
                onChange={(event) => setFrom(event.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-input bg-card px-3"
              />
            </label>
            <label className="text-sm">
              To
              <input
                type="date"
                value={to}
                onChange={(event) => setTo(event.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-input bg-card px-3"
              />
            </label>
          </div>
          {from && to && from > to ? (
            <p className="mt-2 text-sm text-destructive">The end date is before the start date.</p>
          ) : null}
          <fieldset className="mt-4">
            <legend className="text-sm font-semibold">Restaurant</legend>
            <label className="mt-2 flex items-center gap-2 text-sm">
              <input
                type="radio"
                name="export-scope"
                checked={scope === "all"}
                onChange={() => setScope("all")}
              />
              All restaurants
            </label>
            <label className="mt-2 flex items-center gap-2 text-sm">
              <input
                type="radio"
                name="export-scope"
                checked={scope === "one"}
                onChange={() => setScope("one")}
              />
              One restaurant
            </label>
            <select
              value={restaurant}
              disabled={scope !== "one"}
              onChange={(event) => setRestaurant(event.target.value)}
              className="mt-2 h-10 w-full rounded-xl border border-input bg-card px-3 text-sm disabled:opacity-50"
            >
              <option value="">Choose a restaurant</option>
              {restaurants.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </select>
          </fieldset>
          <p className="mt-4 rounded-xl bg-secondary px-3 py-2 text-sm text-muted-foreground">
            Columns: order code, date, restaurant, items, quantities, total, status.
          </p>
          <div className="mt-6 flex justify-end gap-2">
            <Dialog.Close
              type="button"
              className="h-10 rounded-xl border border-border px-4 text-sm font-semibold"
            >
              Cancel
            </Dialog.Close>
            {datesReady && restaurantReady ? (
              <a
                href={exportHref}
                className="inline-flex h-10 items-center gap-1.5 rounded-xl bg-primary px-4 text-sm font-medium text-primary-foreground"
              >
                <Download className="size-4" aria-hidden />
                Export
              </a>
            ) : (
              <button
                type="button"
                disabled
                className="inline-flex h-10 items-center gap-1.5 rounded-xl bg-primary px-4 text-sm font-medium text-primary-foreground opacity-50"
              >
                <Download className="size-4" aria-hidden />
                Export
              </button>
            )}
          </div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}
