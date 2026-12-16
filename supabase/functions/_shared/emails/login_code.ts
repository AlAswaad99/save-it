import { emailDocument, escapeHtml, paragraph } from "./layout.ts";

const supportEmail = "contact@arisehub.org";

export function loginCodeEmail(code: string): { subject: string; text: string; html: string } {
  const subject = "Your Save It code";
  const text = [
    `Your Save It code is ${code}.`,
    "It expires in 10 minutes.",
    "If you did not request this email, you can ignore it.",
    "",
    `Support: ${supportEmail}`,
  ].join("\n");
  const html = emailDocument({
    title: subject,
    preheader: `Your Save It code is ${code}. It expires in 10 minutes.`,
    supportEmail,
    rows: [
      paragraph("Your code is", "24px"),
      `<tr><td style="padding:8px 32px 0 32px;font-family:Arial,sans-serif;font-size:32px;line-height:40px;letter-spacing:6px;font-weight:700;color:#1C1B19;">${escapeHtml(code)}</td></tr>`,
      paragraph("It expires in 10 minutes."),
      paragraph("If you did not request this email, you can ignore it."),
    ].join("\n"),
  });
  return { subject, text, html };
}
