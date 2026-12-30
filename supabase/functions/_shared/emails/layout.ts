import artwork from "./artwork.json" with { type: "json" };

export function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

const font = "font-family:'Titillium Web',Arial,sans-serif;";
const body = `${font}font-size:16px;line-height:24px;color:#1C1B19;`;
const muted = "color:#6B635C;";
const link = "color:#587738;text-decoration:underline;font-weight:700;";
const table =
  'role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0"';

function image(id: keyof typeof artwork) {
  return {
    filename: `save-it-${id}.png`,
    content_id: `save-it-${id}`,
    content_type: "image/png",
    content: artwork[id],
  };
}

export type Email = {
  subject: string;
  text: string;
  html: string;
  attachments: ReturnType<typeof image>[];
};

/** Inline styles and a fixed Outlook wrapper keep the card readable without CSS support. */
export function emailDocument(input: {
  subject: string;
  text: string;
  preheader: string;
  rows: string;
  supportEmail: string;
  welcomeArt?: boolean;
}): Email {
  const support = escapeHtml(input.supportEmail);
  const mailto = `<a href="mailto:${support}" style="${link}">${support}</a>`;
  const attachments = [image("logo")];
  if (input.welcomeArt) {
    attachments.push(image("cycle"));
  }
  const welcomeFooter = input.welcomeArt
    ? `<tr><td style="padding-top:20px;"><div style="border-top:1px solid #E7E2DA;padding-top:12px;${body}${muted}">Questions? Write to us at ${mailto}</div></td></tr>`
    : "";
  const html = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(input.subject)}</title>
</head>
<body style="margin:0;padding:0;background:#F7F3EC;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">${
    escapeHtml(input.preheader)
  }</div>
<table ${table} bgcolor="#F7F3EC">
<tr><td align="center" style="padding:24px 16px 32px;">
<!--[if mso]><table role="presentation" width="536" cellpadding="0" cellspacing="0" border="0"><tr><td><![endif]-->
<table ${table} style="max-width:536px;">
<tr><td align="center" style="padding-bottom:20px;${font}font-weight:700;color:#587738;">
<img src="cid:save-it-logo" width="112" height="112" alt="Save It" style="display:block;border:0;">
</td></tr>
<tr><td bgcolor="#FFFFFF" style="border-radius:20px;padding:32px 24px;">
<table ${table}>
${
    input.welcomeArt
      ? '<tr><td align="center" style="padding-bottom:20px;"><img src="cid:save-it-cycle" width="172" alt="" style="display:block;border:0;max-width:100%;height:auto;"></td></tr>'
      : ""
  }
${input.rows}
${welcomeFooter}
</table>
</td></tr>
<tr><td align="center" style="padding-top:24px;${font}font-size:14px;line-height:22px;${muted}">
Save It · Abu Dhabi, UAE · ${mailto}
</td></tr>
</table>
<!--[if mso]></td></tr></table><![endif]-->
</td></tr>
</table>
</body>
</html>`;
  return { subject: input.subject, text: input.text, html, attachments };
}

export function heading(value: string, centered = false): string {
  return `<tr><td align="${
    centered ? "center" : "left"
  }" style="${body}font-size:26px;line-height:32px;font-weight:700;overflow-wrap:anywhere;">${
    escapeHtml(value)
  }</td></tr>`;
}

export function paragraph(
  value: string,
  centered = false,
  secondary = false,
): string {
  return `<tr><td align="${
    centered ? "center" : "left"
  }" style="padding-top:18px;${body}${
    secondary ? muted : ""
  }overflow-wrap:anywhere;">${escapeHtml(value)}</td></tr>`;
}

export function codePanel(code: string, pickup = false): string {
  return `<tr><td align="center" style="padding-top:20px;">
<table ${table} style="max-width:${pickup ? "100%" : "280px"};">
<tr><td align="center" bgcolor="#E4EFD8" style="border-radius:16px;padding:18px 8px;${body}">
${
    pickup
      ? '<div style="color:#2C4A1E;font-size:13px;line-height:20px;letter-spacing:1px;font-weight:700;">PICKUP CODE</div>'
      : ""
  }
<div style="font-size:36px;line-height:48px;font-weight:700;letter-spacing:6px;white-space:nowrap;">${
    escapeHtml(code)
  }</div>
${
    pickup
      ? '<div style="font-size:14px;line-height:20px;">Show this code or the QR code in the app</div>'
      : ""
  }
</td></tr>
</table>
</td></tr>`;
}

export type Item = { name: string; quantity: string; lineTotal: string };

export function money(value: string): string {
  const amount = Number(value);
  return Number.isFinite(amount) ? amount.toFixed(2) : value;
}

export function itemText(items: Item[]): string[] {
  return items.map((item) =>
    `${item.name} × ${item.quantity} (AED ${money(item.lineTotal)})`
  );
}

export function itemRows(items: Item[]): string {
  return items.map((item) =>
    `<tr>
<td style="padding:12px 8px 0 0;${body}overflow-wrap:anywhere;">${
      escapeHtml(item.name)
    } × ${escapeHtml(item.quantity)}</td>
<td align="right" style="padding-top:12px;${body}white-space:nowrap;">AED ${
      escapeHtml(money(item.lineTotal))
    }</td>
</tr>`
  ).join("\n");
}

export function details(rows: string): string {
  return `<tr><td style="padding-top:16px;"><table ${table}>${rows}</table></td></tr>`;
}

export function detail(label: string, value: string): string {
  return `<tr><td valign="top" width="34%" style="padding:12px 12px 0 0;${body}${muted}">${
    escapeHtml(label)
  }</td>
<td valign="top" style="padding-top:12px;${body}overflow-wrap:anywhere;">${value}</td></tr>`;
}
