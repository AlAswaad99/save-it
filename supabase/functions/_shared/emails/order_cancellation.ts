import {
  details,
  type Email,
  emailDocument,
  escapeHtml,
  heading,
  type Item,
  itemRows,
  itemText,
  paragraph,
} from "./layout.ts";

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
  items: Item[];
  supportEmail: string;
}): Email {
  const subject = "Order cancelled";
  const reason = reasonLabels[input.reason] ?? input.reason;
  const reassurance =
    "There’s nothing to pay. This doesn’t count as a missed pickup.";
  const text = [
    `${input.restaurant} cancelled this order.`,
    `Reason: ${reason}`,
    ...(input.note ? [`Note: ${input.note}`] : []),
    ...itemText(input.items),
    "",
    apology,
    reassurance,
    explore,
    "",
    `Support: ${input.supportEmail}`,
  ].join("\n");

  return emailDocument({
    subject,
    text,
    preheader: `${input.restaurant} cancelled this order. ${apology}`,
    supportEmail: input.supportEmail,
    rows: [
      heading("Your order was cancelled"),
      paragraph(`${input.restaurant} cancelled your order.`),
      `<tr><td style="padding-top:20px;"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
<tr><td bgcolor="#F8E0DE" style="padding:16px;border-radius:16px;font-family:'Titillium Web',Arial,sans-serif;overflow-wrap:anywhere;">
<div style="color:#8E1E24;font-size:13px;line-height:20px;letter-spacing:1px;font-weight:700;">REASON</div>
<div style="font-size:20px;line-height:26px;font-weight:700;color:#1C1B19;">${
        escapeHtml(reason)
      }</div>
</td></tr></table></td></tr>`,
      input.note ? paragraph(`Note: ${input.note}`) : "",
      details(itemRows(input.items)),
      paragraph(apology),
      paragraph(reassurance),
      paragraph(explore),
    ].join("\n"),
  });
}
