import { emailDocument, escapeHtml, paragraph } from "./layout.ts";

const reasonLabels: Record<string, string> = {
  sold_out: "Sold out",
  closing_early: "Closing early",
  customer_request: "Customer request",
  other: "Other",
};

const apology = "We're sorry this order was cancelled.";
const explore = "Open the Save It app to explore other restaurants.";

export function orderCancellationEmail(input: {
  restaurant: string;
  reason: string;
  note: string;
  items: { name: string; quantity: string; lineTotal: string }[];
  supportEmail: string;
}): { subject: string; text: string; html: string } {
  const subject = "Order cancelled";
  const reason = reasonLabels[input.reason] ?? input.reason;
  const itemText = input.items.map(
    (item) => `${item.name} × ${item.quantity} (AED ${money(item.lineTotal)})`,
  );
  const text = [
    `${input.restaurant} cancelled this order.`,
    `Reason: ${reason}`,
    ...(input.note ? [`Note: ${input.note}`] : []),
    ...itemText,
    "",
    apology,
    explore,
    "",
    `Support: ${input.supportEmail}`,
  ].join("\n");

  const itemRows = input.items.map((item) => `<tr>
<td style="padding:8px 0 0 0;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">${escapeHtml(item.name)}</td>
<td align="right" style="padding:8px 12px 0 12px;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">${escapeHtml(item.quantity)}</td>
<td align="right" style="padding:8px 0 0 0;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">AED ${escapeHtml(money(item.lineTotal))}</td>
</tr>`).join("\n");

  const html = emailDocument({
    title: subject,
    preheader: `${input.restaurant} cancelled this order. ${apology}`,
    supportEmail: input.supportEmail,
    rows: [
      paragraph(`${input.restaurant} cancelled this order.`, "24px"),
      paragraph(`Reason: ${reason}`),
      input.note ? paragraph(`Note: ${input.note}`) : "",
      `<tr><td style="padding:16px 32px 0 32px;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
${itemRows}
</table>
</td></tr>`,
      paragraph(apology),
      paragraph(explore),
    ].join("\n"),
  });
  return { subject, text, html };
}

function money(value: string): string {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return value;
  }
  return number.toFixed(2);
}
