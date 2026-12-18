import assert from "node:assert/strict";
import type { SupabaseClient } from "npm:@supabase/supabase-js@2";
import { deviceTokens } from "./devices.ts";

function client(data: unknown, error: unknown): SupabaseClient {
  return {
    from: () => ({ select: () => ({ eq: () => Promise.resolve({ data, error }) }) }),
  } as unknown as SupabaseClient;
}

Deno.test("failed token lookup rejects delivery for retry", async () => {
  await assert.rejects(deviceTokens(client(null, { message: "timeout" }), "user"));
});

Deno.test("successful lookup distinguishes no devices and registered devices", async () => {
  assert.deepEqual(await deviceTokens(client([], null), "user"), []);
  assert.deepEqual(await deviceTokens(client([{ token: "one" }], null), "user"), ["one"]);
});
