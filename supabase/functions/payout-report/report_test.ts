import assert from "node:assert/strict";
import { PDFDocument } from "npm:pdf-lib@1.17.1";
import { handle } from "./handler.ts";
import { csv, type Payout, pdf } from "./report.ts";

const fixture: Payout = {
  restaurant: 'Bakery, "West"',
  restaurant_id: "11000000-0000-4000-8000-000000000001",
  month: "2026-12",
  orders: 2,
  sales: "21.06",
  commission: "3.21",
  due: "17.85",
  rows: [
    { code: "BBBB22", collected_at: "2026-12-01 00:00:00", total: "10.04" },
    { code: "CCCC22", collected_at: "2026-12-31 23:59:59", total: "11.02" },
  ],
};

Deno.test("CSV preserves decimals, Unicode, quotes and Excel line endings", () => {
  const output = csv(fixture);
  assert.ok(output.startsWith('\uFEFFRestaurant,"Bakery, ""West""",\r\n'));
  assert.ok(
    output.includes(
      "Sales (AED),21.06,\r\nSave It commission (AED),3.21,\r\nAmount due (AED),17.85,",
    ),
  );
  assert.ok(output.endsWith('"CCCC22",2026-12-31 23:59:59,11.02\r\n'));
  assert.equal(output.match(/commission/g)?.length, 1);
  assert.ok(csv({ ...fixture, restaurant: "مخبز" }).includes("مخبز"));
  assert.ok(csv({ ...fixture, restaurant: "=1+1" }).includes("'=1+1"));
});

Deno.test("PDF opens for zero, full and overflow pages", async () => {
  for (const [orders, pages] of [[0, 1], [27, 1], [28, 2], [55, 3]]) {
    const rows = Array.from({ length: orders }, () => fixture.rows[0]);
    const document = await PDFDocument.load(
      await pdf({ ...fixture, restaurant: "مخبز", orders, rows }),
    );
    assert.equal(document.getPageCount(), pages);
    assert.equal(document.getSubject(), "مخبز");
  }
});

const path = "https://example.org/payout-report?";
function request(query: string) {
  return new Request(path + query, {
    headers: { Authorization: "Bearer fixture" },
  });
}

Deno.test("bad requests fail before reaching the database", async () => {
  assert.equal((await handle(new Request(path))).status, 401);
  assert.equal(
    (await handle(new Request(path, { method: "POST" }))).status,
    405,
  );
  assert.equal(
    (await handle(new Request(path, { method: "OPTIONS" }))).status,
    204,
  );
  for (
    const query of [
      "month=2026-13&format=pdf",
      "month=2026-01&format=xls",
      "month=2026-01&format=pdf&restaurant_id=bad",
      "format=csv",
      "month=0000-01&format=pdf",
    ]
  ) {
    assert.equal((await handle(request(query))).status, 400);
  }
});

Deno.test("download forwards caller identity and selected month, honors denied access", async () => {
  const original = globalThis.fetch;
  const env = {
    SUPABASE_URL: "https://example.org",
    SUPABASE_ANON_KEY: "fixture",
  };
  const saved = Object.keys(env).map((key) =>
    [key, Deno.env.get(key)] as const
  );
  let denied = false;
  try {
    for (const [key, value] of Object.entries(env)) Deno.env.set(key, value);
    globalThis.fetch = async (url, init) => {
      const call = new Request(url, init);
      assert.equal(call.url, "https://example.org/rest/v1/rpc/payout_summary");
      assert.equal(call.headers.get("authorization"), "Bearer fixture");
      assert.deepEqual(await call.json(), {
        month: "2026-12-01",
        restaurant_id: fixture.restaurant_id,
      });
      return denied
        ? Response.json({ message: "SI001" }, { status: 400 })
        : Response.json(fixture);
    };
    for (const format of ["pdf", "csv"]) {
      const response = await handle(
        request(
          "month=2026-12&format=" + format + "&restaurant_id=" +
            fixture.restaurant_id,
        ),
      );
      assert.equal(response.status, 200);
      assert.ok(
        response.headers.get("Content-Disposition")?.endsWith(
          "2026-12." + format + '"',
        ),
      );
      assert.equal(response.headers.get("Cache-Control"), "private, no-store");
      if (format === "pdf") {
        const doc = await PDFDocument.load(await response.arrayBuffer());
        assert.equal(doc.getSubject(), fixture.restaurant);
      } else {assert.deepEqual(
          new Uint8Array(await response.arrayBuffer()),
          new TextEncoder().encode(csv(fixture)),
        );}
    }
    denied = true;
    assert.equal(
      (await handle(
        request(
          "month=2026-12&format=csv&restaurant_id=" + fixture.restaurant_id,
        ),
      )).status,
      403,
    );
  } finally {
    globalThis.fetch = original;
    for (const [key, value] of saved) {
      if (value === undefined) Deno.env.delete(key);
      else Deno.env.set(key, value);
    }
  }
});
