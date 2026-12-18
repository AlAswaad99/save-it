export type OrderCsvRow = {
  code: string;
  date: string;
  restaurant: string;
  items: string;
  quantities: string;
  total: string;
  status: string;
};

const columns: Array<keyof OrderCsvRow> = [
  "code",
  "date",
  "restaurant",
  "items",
  "quantities",
  "total",
  "status",
];

const headers = [
  "order code",
  "date",
  "restaurant",
  "items",
  "quantities",
  "total",
  "status",
];

/** UTF-8 CSV with a BOM and CRLF, so Excel opens the agreed columns. */
export function ordersCsv(rows: OrderCsvRow[], first = true): string {
  const lines = [
    ...(first ? [headers.map(csvCell).join(",")] : []),
    ...rows.map((row) => columns.map((column) => csvCell(row[column] ?? "")).join(",")),
  ];
  return `${first ? "\uFEFF" : ""}${lines.join("\r\n")}\r\n`;
}

function csvCell(value: string): string {
  if (/[",\r\n]/.test(value)) {
    return `"${value.replaceAll('"', '""')}"`;
  }
  return value;
}

export function validRestaurantFilter(values: string[]) {
  return values.length === 0 || (values.length === 1 &&
    /^[a-f0-9]{8}-(?:[a-f0-9]{4}-){3}[a-f0-9]{12}$/i.test(values[0]));
}
