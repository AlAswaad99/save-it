/** Maps an `SIxxx` code, or an edge-function code, to the admin message. */
const messages: Record<string, string> = {
  SI001: "You cannot do that.",
  SI040: "Choose a reason for the cancellation.",
  SI041: "This order cannot be cancelled.",
  SI070: "You cannot reset or deactivate your own account.",
  email_in_use: "An account with this email already exists.",
  password_too_short: "The password must be at least 12 characters.",
};

export function messageForCode(code: string): string {
  return messages[code] ?? `Something went wrong (${code}).`;
}
