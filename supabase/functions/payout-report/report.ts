import { PDFDocument, rgb, StandardFonts } from "npm:pdf-lib@1.17.1";

// Monetary strings come directly from Postgres numeric. Never round again here.
export type Payout = {
  month: string;
  restaurant: string;
  restaurant_id: string;
  orders: number;
  sales: string;
  commission: string;
  due: string;
  rows: { code: string; collected_at: string; total: string }[];
};

function csvText(value: string) {
  const safe = /^\s*[=+@-]/.test(value) ? "'" + value : value;
  return '"' + safe.replaceAll('"', '""') + '"';
}

export function csv(report: Payout) {
  const lines = [
    ["Restaurant", csvText(report.restaurant), ""],
    ["Month (Asia/Dubai)", report.month, ""],
    ["Collected orders", report.orders, ""],
    ["Sales (AED)", report.sales, ""],
    ["Save It commission (AED)", report.commission, ""],
    ["Amount due (AED)", report.due, ""],
    ["", "", ""],
    ["Order code", "Collected (Asia/Dubai)", "Sale (AED)"],
    ...report.rows.map(
      (row) => [csvText(row.code), row.collected_at, row.total],
    ),
  ];
  return "\uFEFF" + lines.map((line) => line.join(",")).join("\r\n") + "\r\n";
}

export async function pdf(report: Payout) {
  const doc = await PDFDocument.create();
  doc.setTitle("Save It | Monthly payout | " + report.month);
  doc.setSubject(report.restaurant);
  const regular = await doc.embedFont(StandardFonts.Helvetica);
  const bold = await doc.embedFont(StandardFonts.HelveticaBold);
  const ink = rgb(0.10, 0.19, 0.16);
  const green = rgb(0.10, 0.39, 0.26);
  const muted = rgb(0.30, 0.37, 0.34);
  const wash = rgb(0.92, 0.96, 0.93);
  const name = report.restaurant.replace(/\s+/g, " ").trim();
  // Standard PDF fonts only cover WinAnsi. Use the unique account reference
  // instead of failing the entire download for an unsupported name.
  const supported = new Set(bold.getCharacterSet());
  const label = [...name].every((c) => supported.has(c.codePointAt(0)!))
    ? name
    : "Restaurant " + report.restaurant_id;
  const perPage = 27;
  const count = Math.max(1, Math.ceil(report.rows.length / perPage));
  for (let i = 0; i < count; i++) {
    const page = doc.addPage([595, 842]);
    const text = (
      value: string,
      x: number,
      y: number,
      size = 10,
      font = regular,
      color = ink,
      right = false,
      width = 507,
    ) => {
      size = Math.min(size, width / font.widthOfTextAtSize(value, 1));
      if (right) x -= font.widthOfTextAtSize(value, size);
      page.drawText(value, { x, y, size, font, color });
    };
    const band = (y: number, height: number) => {
      page.drawRectangle({ x: 44, y, width: 507, height, color: wash });
    };
    text("Save It", 44, 785, 21, bold, green);
    text(
      "MONTHLY PAYOUT   /   " + report.month,
      551,
      787,
      11,
      bold,
      green,
      true,
    );
    text(label, 44, 746, 20, bold);
    band(658, 65);
    const stats = [
      ["Collected orders", String(report.orders)],
      ["Sales", report.sales],
      ["Commission", report.commission],
      ["Amount due", report.due],
    ];
    stats.forEach(([key, value], index) => {
      const x = 56 + index * 126;
      text(key, x, 699, 10, regular, muted);
      text(value, x, 675, 15, bold, index === 3 ? green : ink, false, 112);
    });
    text(
      "All amounts in AED. Commission is rounded once for the month using each order’s saved rate.",
      44,
      638,
      10,
      regular,
      muted,
    );
    text("Order code", 54, 604, 10, bold, green);
    text("Collected (Asia/Dubai)", 195, 604, 10, bold, green);
    text("Sale (AED)", 541, 604, 10, bold, green, true);
    const rows = report.rows.slice(i * perPage, (i + 1) * perPage);
    if (!rows.length) {
      text("No orders were collected this month.", 54, 568, 12, regular, muted);
    }
    rows.forEach((row, index) => {
      const y = 580 - index * 19;
      if (index % 2 === 0) band(y - 5, 19);
      text(row.code, 54, y, 10, bold);
      text(row.collected_at, 195, y);
      text(row.total, 541, y, 10, regular, ink, true);
    });
    text("Save It   /   Restaurant payout", 44, 44, 9, regular, muted);
    text("Page " + (i + 1) + " of " + count, 551, 44, 9, regular, muted, true);
  }
  return doc.save();
}
