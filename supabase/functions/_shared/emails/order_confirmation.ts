import { emailDocument, escapeHtml, paragraph } from "./layout.ts";

const sustainability =
  "You are now with many others who have joined this good sustainability act of helping to reduce food waste in the UAE whilst saving money too - it's a win win!";

export function orderConfirmationEmail(input: {
  name: string;
  code: string;
  restaurantName: string;
  address: string;
  directionsUrl: string;
  windowStart: string;
  windowEnd: string;
  items: { name: string; quantity: string; lineTotal: string }[];
  total: string;
  supportEmail: string;
  subject?: string;
}): { subject: string; text: string; html: string } {
  const subject = input.subject || "You've saved it!";
  const window = `${dubaiWhen(input.windowStart)} to ${dubaiWhen(input.windowEnd)}`;
  const directions = input.directionsUrl.startsWith("https://") ? input.directionsUrl : "";
  const itemText = input.items.map(
    (item) => `${item.name} × ${item.quantity} (AED ${money(item.lineTotal)})`,
  );
  const text = [
    `Hi ${input.name},`,
    "",
    `Your code is ${input.code}.`,
    input.restaurantName,
    input.address,
    ...(directions ? [`Directions: ${directions}`] : []),
    `Pickup: ${window}`,
    "",
    ...itemText,
    "",
    `Total to pay at the counter: AED ${money(input.total)}`,
    "",
    sustainability,
    "",
    `Support: ${input.supportEmail}`,
  ].join("\n");

  const itemRows = input.items.map((item) => `<tr>
<td style="padding:8px 0 0 0;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">${escapeHtml(item.name)}</td>
<td align="right" style="padding:8px 12px 0 12px;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">${escapeHtml(item.quantity)}</td>
<td align="right" style="padding:8px 0 0 0;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">AED ${escapeHtml(money(item.lineTotal))}</td>
</tr>`).join("\n");

  const directionsRow = directions
    ? `<tr><td style="padding:8px 32px 0 32px;font-family:Arial,sans-serif;font-size:16px;line-height:24px;"><a href="${escapeHtml(directions)}" style="color:#5B7B3A;text-decoration:underline;">Directions</a></td></tr>`
    : "";

  const html = emailDocument({
    title: subject,
    preheader: `Your code is ${input.code}. Pay AED ${money(input.total)} at the counter.`,
    supportEmail: input.supportEmail,
    rows: [
      paragraph(`Hi ${input.name},`, "24px"),
      `<tr><td style="padding:16px 32px 0 32px;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">Your code is</td></tr>`,
      `<tr><td style="padding:8px 32px 0 32px;font-family:Arial,sans-serif;font-size:32px;line-height:40px;letter-spacing:4px;font-weight:700;color:#1C1B19;">${escapeHtml(input.code)}</td></tr>`,
      paragraph(input.restaurantName),
      paragraph(input.address, "4px"),
      directionsRow,
      paragraph(`Pickup: ${window}`),
      `<tr><td style="padding:16px 32px 0 32px;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
${itemRows}
</table>
</td></tr>`,
      paragraph(`Total to pay at the counter: AED ${money(input.total)}`),
      paragraph(sustainability),
    ].join("\n"),
  });
  return { subject, text, html };
}

function dubaiWhen(value: string): string {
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

function money(value: string): string {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return value;
  }
  return number.toFixed(2);
}
