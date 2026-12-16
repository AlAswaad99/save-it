const reasonLabels: Record<string, string> = {
  sold_out: "Sold out",
  closing_early: "Closing early",
  customer_request: "Customer request",
  other: "Other",
};

export function pushContent(
  template: string,
  payload: Record<string, unknown>,
): { title: string; body: string } | null {
  const text = (key: string) => {
    const value = payload[key];
    return value === null || value === undefined ? "" : String(value);
  };

  switch (template) {
    case "order_confirmed":
      return {
        title: "You've saved it!",
        body: `Hi ${text("name")}, your order is reserved, you saved it!`,
      };
    case "pickup_reminder":
      return {
        title: "Pickup closes soon",
        body: `Collect from ${text("restaurant")} by ${dubaiClock(text("end"))}`,
      };
    case "order_cancelled":
      return {
        title: "Order cancelled",
        body: `${text("restaurant")} cancelled your order: ${reasonLabels[text("reason")] ?? text("reason")}`,
      };
    case "order_expired":
      return {
        title: "Order expired",
        body: `Your order from ${text("restaurant")} wasn't collected in time`,
      };
    case "new_order":
      return {
        title: "New order",
        body: `${text("item_count")} items, AED ${money(payload.total)}, pickup ${dubaiClock(text("window_start"))} to ${dubaiClock(text("window_end"))}`,
      };
    default:
      return null;
  }
}

function dubaiClock(value: string): string {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    return value;
  }
  return new Intl.DateTimeFormat("en-GB", {
    timeZone: "Asia/Dubai",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).format(date);
}

function money(value: unknown): string {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return String(value ?? "");
  }
  return Number.isInteger(number) ? String(number) : number.toFixed(2);
}
