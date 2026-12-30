import { type Email, emailDocument, heading, paragraph } from "./layout.ts";

const walkthrough =
  "Join many others in reducing food waste as food venues around Abu Dhabi share their surplus food every evening at a discounted rate! Why let good food go to waste?";

export function welcomeEmail(input: {
  name: string;
  supportEmail: string;
}): Email {
  const subject = "You're in! Welcome to Save It";
  const greeting = `Hi ${input.name}, Marhaba!`;
  const welcome =
    "Welcome to Save It! You are now with many others who have joined this good sustainability act of helping to reduce food waste in the UAE whilst saving money too - it's a win win!";
  const text = [
    `${greeting} ${welcome}`,
    "",
    walkthrough,
    "",
    `Support: ${input.supportEmail}`,
  ].join("\n");
  return emailDocument({
    subject,
    text,
    preheader: `${greeting} ${welcome}`,
    supportEmail: input.supportEmail,
    welcomeArt: true,
    rows: [heading(greeting), paragraph(welcome), paragraph(walkthrough)].join(
      "\n",
    ),
  });
}
