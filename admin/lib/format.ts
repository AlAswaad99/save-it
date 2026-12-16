const months = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
];

function dubaiParts(value: string) {
  const parts = Object.fromEntries(
    new Intl.DateTimeFormat("en-GB", {
      timeZone: "Asia/Dubai",
      year: "numeric",
      month: "2-digit",
      day: "2-digit",
      hour: "2-digit",
      minute: "2-digit",
      hourCycle: "h23",
    })
      .formatToParts(new Date(value))
      .map((part) => [part.type, part.value]),
  );
  return {
    day: Number(parts.day),
    month: months[Number(parts.month) - 1] ?? "",
    year: parts.year ?? "",
    time: `${parts.hour}:${parts.minute}`,
  };
}

export function formatDate(value: string): string {
  const parts = dubaiParts(value);
  return `${parts.day} ${parts.month} ${parts.year}`;
}

export function formatDateTime(value: string): string {
  const parts = dubaiParts(value);
  return `${parts.day} ${parts.month} ${parts.time}`;
}

export function formatWindow(start: string, end: string): string {
  const from = dubaiParts(start);
  const to = dubaiParts(end);
  if (from.day === to.day && from.month === to.month && from.year === to.year) {
    return `${from.day} ${from.month}, ${from.time} to ${to.time}`;
  }
  return `${formatDateTime(start)} to ${formatDateTime(end)}`;
}

export function formatPhone(phone: string | null): string {
  if (!phone) {
    return "–";
  }
  const match = phone.match(/^\+971(\d{9})$/);
  if (!match?.[1]) {
    return phone;
  }
  const digits = match[1];
  return `+971 ${digits.slice(0, 2)} ${digits.slice(2, 5)} ${digits.slice(5)}`;
}

export function formatAed(value: string | number): string {
  const text = String(value);
  const [whole, fraction = ""] = text.split(".");
  if (fraction === "" || /^0+$/.test(fraction)) {
    return `AED ${whole}`;
  }
  return `AED ${whole}.${fraction.padEnd(2, "0").slice(0, 2)}`;
}

export function codeInMessage(message: string): string {
  return message.match(/SI\d{3}/)?.[0] ?? "SI001";
}
