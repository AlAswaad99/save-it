import assert from "node:assert/strict";
import { loginCodeEmail } from "./login_code.ts";
import { renderEmail } from "./render.ts";
import type { Email } from "./layout.ts";

const support = "contact@arisehub.org";

function checkImages(message: Email, ids: string[]) {
  assert.deepEqual(message.attachments.map((item) => item.content_id), ids);
  for (const item of message.attachments) {
    assert.ok(message.html.includes(`src="cid:${item.content_id}"`));
    assert.equal(item.content_type, "image/png");
    assert.ok(item.content.startsWith("iVBORw0KGgo"));
  }
  assert.ok(message.html.includes(`href="mailto:${support}"`));
  assert.ok(message.text.includes(support));
}

Deno.test("login preserves leading zeroes and the expiry notice", () => {
  const message = loginCodeEmail("012345");
  checkImages(message, ["save-it-logo"]);
  for (const part of [message.text, message.html]) {
    assert.ok(part.includes("012345"));
    assert.ok(part.includes("10 minutes"));
  }
  assert.ok(!message.html.split("<table")[0].includes("012345"));
});

Deno.test("welcome adds the illustration and escapes the customer name", () => {
  const message = renderEmail("welcome", { name: "Sara & <Co>" }, support);
  assert.ok(message);
  checkImages(message, ["save-it-logo", "save-it-cycle"]);
  assert.ok(message.html.includes("Sara &amp; &lt;Co&gt;"));
  assert.ok(message.text.includes("Sara & <Co>"));
});

Deno.test("confirmation shows Dubai pickup time, total and HTTPS directions", () => {
  const payload = {
    name: "Sara",
    code: "K7Q2MX",
    restaurant_name: "Olive Grove Bakery",
    address: "Shams Boutik",
    window_start: "2026-10-29T16:00:00Z",
    window_end: "2026-10-29T17:30:00Z",
    directions_url: "https://example.com/?a=1&b=2",
    items: [{ name: "Croissant box", quantity: 2, line_total: 30 }],
    total: 30,
  };
  const message = renderEmail("order_confirmation", payload, support);
  assert.ok(message);
  checkImages(message, ["save-it-logo"]);
  for (const part of [message.text, message.html]) {
    assert.ok(part.includes("29 October, 20:00 to 21:30"));
    assert.ok(part.includes("Croissant box × 2"));
    assert.ok(part.includes("AED 30.00"));
  }
  assert.ok(message.html.includes("https://example.com/?a=1&amp;b=2"));
  const unsafe = renderEmail("order_confirmation", {
    ...payload,
    directions_url: "javascript:alert(1)",
  }, support);
  assert.ok(unsafe && !unsafe.html.includes("javascript:"));
});

Deno.test("cancellation escapes the reason note and keeps plain text readable", () => {
  const message = renderEmail("order_cancellation", {
    restaurant: "Marina Grill",
    reason: "other",
    note: "Kitchen <closed>",
    items: [{ name: "Fish box", quantity: 1, line_total: 18 }],
  }, support);
  assert.ok(message);
  checkImages(message, ["save-it-logo"]);
  assert.ok(message.html.includes("Kitchen &lt;closed&gt;"));
  assert.ok(message.text.includes("Kitchen <closed>"));
});
