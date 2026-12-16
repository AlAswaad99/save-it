import { welcomeEmail } from "./welcome.ts";

type Rendered = { subject: string; text: string; html: string };

/** Enough HTML to send. T10.6 replaces the order templates with the branded layout. */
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
    return confirmation(payload, text);
  }
  if (template === "order_cancellation") {
    return cancellation(payload, text, fallbackSupport);
  }
  return null;
}

function confirmation(
  payload: Record<string, unknown>,
  text: (key: string) => string,
): Rendered {
  const items = itemLines(payload.items);
  const body = [
    `Hi ${text("name")},`,
    "",
    `Your code is ${text("code")}.`,
    text("restaurant_name"),
    text("address"),
    text("directions_url") ? `Directions: ${text("directions_url")}` : "",
    `Pickup: ${text("window_start")} to ${text("window_end")}`,
    "",
    ...items,
    "",
    `Total to pay at the counter: AED ${text("total")}`,
    "",
    "You are now with many others who have joined this good sustainability act of helping to reduce food waste in the UAE whilst saving money too - it's a win win!",
  ].filter((line) => line !== undefined);
  return {
    subject: text("subject") || "You've saved it!",
    text: body.join("\n"),
    html: `<p>${escapeHtml(body.join("\n")).replaceAll("\n", "<br>")}</p>`,
  };
}

function cancellation(
  payload: Record<string, unknown>,
  text: (key: string) => string,
  support: string,
): Rendered {
  const items = itemLines(payload.items);
  const note = text("note");
  const lines = [
    `${text("restaurant")} cancelled this order.`,
    `Reason: ${text("reason")}`,
    note ? `Note: ${note}` : "",
    ...items,
    "",
    "We're sorry this order was cancelled.",
    "Open the Save It app to explore other restaurants.",
    "",
    `Support: ${support}`,
  ].filter((line) => line !== "");
  return {
    subject: "Order cancelled",
    text: lines.join("\n"),
    html: `<p>${escapeHtml(lines.join("\n")).replaceAll("\n", "<br>")}</p>`,
  };
}

function itemLines(value: unknown): string[] {
  if (!Array.isArray(value)) {
    return [];
  }
  return value.map((item) => {
    const row = item as { name?: unknown; quantity?: unknown; line_total?: unknown };
    return `${row.name ?? ""} × ${row.quantity ?? ""} (AED ${row.line_total ?? ""})`;
  });
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;");
}
