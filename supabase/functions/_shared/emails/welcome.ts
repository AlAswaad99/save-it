import { emailDocument, paragraph } from "./layout.ts";

const walkthrough =
  "Join many others in reducing food waste as food venues around Abu Dhabi share their surplus food every evening at a discounted rate! Why let good food go to waste?";

export function welcomeEmail(input: {
  name: string;
  supportEmail: string;
}): { subject: string; text: string; html: string } {
  const subject = "You're in! Welcome to Save It";
  const greeting =
    `Hi ${input.name}, Marhaba! Welcome to Save It! You are now with many others who have joined this good sustainability act of helping to reduce food waste in the UAE whilst saving money too - it's a win win!`;
  const text = [greeting, "", walkthrough, "", `Support: ${input.supportEmail}`].join("\n");
  const html = emailDocument({
    title: subject,
    preheader: greeting,
    supportEmail: input.supportEmail,
    rows: [paragraph(greeting, "24px"), paragraph(walkthrough)].join("\n"),
  });
  return { subject, text, html };
}
