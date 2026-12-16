export function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

/** Table layout with inline CSS. Outlook ignores padding on tables, so it sits on cells. */
export function emailDocument(input: {
  title: string;
  preheader: string;
  rows: string;
  supportEmail: string;
}): string {
  const support = escapeHtml(input.supportEmail);
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${escapeHtml(input.title)}</title>
</head>
<body style="margin:0;padding:0;background:#F7F3EC;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">${escapeHtml(input.preheader)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background:#F7F3EC;">
<tr>
<td align="center" style="padding:32px 16px;">
<!--[if mso]><table role="presentation" width="480" cellpadding="0" cellspacing="0" border="0"><tr><td><![endif]-->
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:480px;background:#FFFFFF;">
<tr>
<td style="padding:32px 32px 0 32px;font-family:Arial,sans-serif;font-size:22px;line-height:28px;font-weight:700;color:#5B7B3A;">Save It</td>
</tr>
${input.rows}
<tr>
<td style="padding:32px;font-family:Arial,sans-serif;font-size:14px;line-height:20px;color:#6B635C;">Support: <a href="mailto:${support}" style="color:#5B7B3A;text-decoration:underline;">${support}</a></td>
</tr>
</table>
<!--[if mso]></td></tr></table><![endif]-->
</td>
</tr>
</table>
</body>
</html>`;
}

export function paragraph(text: string, paddingTop = "16px"): string {
  return `<tr><td style="padding:${paddingTop} 32px 0 32px;font-family:Arial,sans-serif;font-size:16px;line-height:24px;color:#1C1B19;">${escapeHtml(text)}</td></tr>`;
}
