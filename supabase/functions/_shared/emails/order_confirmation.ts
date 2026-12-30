import {
  codePanel,
  detail,
  details,
  type Email,
  emailDocument,
  escapeHtml,
  heading,
  type Item,
  itemRows,
  itemText,
  money,
  paragraph,
} from "./layout.ts";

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
  items: Item[];
  total: string;
  supportEmail: string;
  subject?: string;
}): Email {
  const subject = input.subject || "You've saved it!";
  const date = new Date(input.windowStart);
  const day = Number.isNaN(date.getTime())
    ? ""
    : new Intl.DateTimeFormat("en-GB", {
      timeZone: "Asia/Dubai",
      day: "numeric",
      month: "long",
    }).format(date);
  const window = `${day ? day + ", " : ""}${dubaiWhen(input.windowStart)} to ${
    dubaiWhen(input.windowEnd)
  }`;
  const directions = input.directionsUrl.startsWith("https://")
    ? input.directionsUrl
    : "";
  const reminder =
    "Please collect during the pickup window. Missed pickups count as no-shows.";
  const text = [
    `Hi ${input.name},`,
    "",
    `Your code is ${input.code}.`,
    input.restaurantName,
    input.address,
    ...(directions ? [`Directions: ${directions}`] : []),
    `Pickup: ${window}`,
    "",
    ...itemText(input.items),
    "",
    `Total to pay at the counter: AED ${money(input.total)} incl. VAT`,
    "",
    reminder,
    "",
    sustainability,
    "",
    `Support: ${input.supportEmail}`,
  ].join("\n");

  const directionsLink = directions
    ? `<br><a href="${
      escapeHtml(directions)
    }" style="color:#587738;font-weight:700;text-decoration:underline;">Get directions</a>`
    : "";
  const restaurant = `<strong>${escapeHtml(input.restaurantName)}</strong>` +
    (input.address ? `<br>${escapeHtml(input.address)}` : "") + directionsLink;
  return emailDocument({
    subject,
    text,
    preheader:
      `Your order at ${input.restaurantName} is reserved. Pickup: ${window}.`,
    supportEmail: input.supportEmail,
    rows: [
      heading(`Hi ${input.name}, your order is reserved, you saved it!`),
      codePanel(input.code, true),
      details([
        detail("Restaurant", restaurant),
        detail("Pickup", `<strong>${escapeHtml(window)}</strong>`),
      ].join("\n")),
      details(itemRows(input.items)),
      details(
        detail(
          "To pay at the counter",
          `<strong>AED ${escapeHtml(money(input.total))}</strong> incl. VAT`,
        ),
      ),
      `<tr><td style="padding-top:20px;"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
<tr><td bgcolor="#F8E7C4" style="padding:14px 16px;border-radius:12px;font-family:'Titillium Web',Arial,sans-serif;font-size:15px;line-height:22px;color:#1C1B19;">${reminder}</td></tr>
</table></td></tr>`,
      paragraph(sustainability),
    ].join("\n"),
  });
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
