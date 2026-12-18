import assert from "node:assert/strict";
import test from "node:test";
import { renderToStaticMarkup } from "react-dom/server";
import { Pager } from "../components/pager";
import { StatusPill } from "../components/status-pill";

test("all order statuses have readable labels", () => {
  for (const label of ["Reserved", "Cancelled", "Expired", "Collected"]) {
    const html = renderToStaticMarkup(<StatusPill status={label.toLowerCase()} />);
    assert.ok(html.includes(label));
  }
});

test("the first page marks its current link and disables backward navigation", () => {
  const html = renderToStaticMarkup(
    <Pager page={1} pageCount={3} from={1} to={25} count={65}
      hrefFor={(page) => `/orders?page=${page}`} />,
  );
  assert.match(html, /aria-current="page"/);
  assert.match(html, /aria-disabled="true"/);
  assert.ok(html.includes("/orders?page=2"));
  assert.ok(!html.includes("/orders?page=0"));
});
