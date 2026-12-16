import { orderCancellationEmail } from "./order_cancellation.ts";
import { orderConfirmationEmail } from "./order_confirmation.ts";
import { welcomeEmail } from "./welcome.ts";

type Rendered = { subject: string; text: string; html: string };

export function renderEmail(
  template: string,
  payload: Record<string, unknown>,
  fallbackSupport: string,
): Rendered | null {
  const text = (key: string) => {
    const value = payload[key];
    return value === null || value === undefined ? "" : String(value);
  };

  if (template === "welcome") {
    return welcomeEmail({
      name: text("name"),
      supportEmail: text("support_email") || fallbackSupport,
    });
  }
  if (template === "order_confirmation") {
    return orderConfirmationEmail({
      name: text("name"),
      code: text("code"),
      restaurantName: text("restaurant_name"),
      address: text("address"),
      directionsUrl: text("directions_url"),
      windowStart: text("window_start"),
      windowEnd: text("window_end"),
      items: itemLines(payload.items),
      total: text("total"),
      supportEmail: fallbackSupport,
      subject: text("subject"),
    });
  }
  if (template === "order_cancellation") {
    return orderCancellationEmail({
      restaurant: text("restaurant"),
      reason: text("reason"),
      note: text("note"),
      items: itemLines(payload.items),
      supportEmail: fallbackSupport,
    });
  }
  return null;
}

function itemLines(value: unknown): { name: string; quantity: string; lineTotal: string }[] {
  if (!Array.isArray(value)) {
    return [];
  }
  return value.map((item) => {
    const row = item as { name?: unknown; quantity?: unknown; line_total?: unknown };
    return {
      name: row.name === null || row.name === undefined ? "" : String(row.name),
      quantity: row.quantity === null || row.quantity === undefined ? "" : String(row.quantity),
      lineTotal: row.line_total === null || row.line_total === undefined ? "" : String(row.line_total),
    };
  });
}
