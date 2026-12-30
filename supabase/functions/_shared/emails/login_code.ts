import {
  codePanel,
  type Email,
  emailDocument,
  heading,
  paragraph,
} from "./layout.ts";

const supportEmail = "contact@arisehub.org";

export function loginCodeEmail(code: string): Email {
  const subject = "Your Save It code";
  const text = [
    `Your Save It code is ${code}.`,
    "It expires in 10 minutes.",
    "If you did not request this email, you can ignore it.",
    "",
    `Support: ${supportEmail}`,
  ].join("\n");
  return emailDocument({
    subject,
    text,
    preheader:
      "Use this code to continue in Save It. It expires in 10 minutes.",
    supportEmail,
    rows: [
      heading("Your login code", true),
      paragraph("Use this code to continue in Save It:", true),
      codePanel(code),
      paragraph(
        "This code expires in 10 minutes. If you didn't ask for it, you can ignore this email.",
        true,
        true,
      ),
    ].join("\n"),
  });
}
