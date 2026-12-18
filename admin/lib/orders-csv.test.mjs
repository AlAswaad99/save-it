import assert from "node:assert/strict";
import test from "node:test";
import { validRestaurantFilter, isDate, isUuid } from "./validation.ts";
import { ordersCsv } from "./orders-csv.ts";

test("only an omitted restaurant means all restaurants", () => {
  assert.ok(validRestaurantFilter([]));
  const id = "f10e0000-0000-0000-0000-0000000000b1";
  assert.ok(validRestaurantFilter([id]));
  for (const invalid of [[""], ["-".repeat(36)], ["all"], [id, id]]) {
    assert.equal(validRestaurantFilter(invalid), false);
  }
});

test("streamed chunks have one header and BOM", () => {
  const row = { code: "ABC", restaurant: 'West, "Bakery"' };
  assert.equal(ordersCsv([row]) + ordersCsv([row], false), ordersCsv([row, row]));
});

test("validation rejects malformed and repeated scalar parameters", () => {
  assert.ok(isDate("2024-02-29"));
  assert.equal(isDate("2025-02-29"), false);
  assert.equal(isDate(["2024-02-29"]), false);
  assert.equal(isUuid(["f10e0000-0000-0000-0000-0000000000b1"]), false);
});
