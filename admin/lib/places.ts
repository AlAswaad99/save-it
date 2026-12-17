import { requireAdmin } from "@/lib/require-admin";

export async function places(input: unknown, token: unknown, details = false) {
  await requireAdmin();
  if (typeof token !== "string" || !/^[a-zA-Z0-9_-]{1,36}$/.test(token) ||
      typeof input !== "string" || input.length > 256 ||
      (details ? !/^[\w-]+$/.test(input) : input.trim().length < 3)) {
    return Response.json({ error: "Invalid search" }, { status: 400 });
  }
  const key = process.env.GOOGLE_PLACES_KEY;
  if (!key) return Response.json({ error: "Places is not configured" }, { status: 503 });

  const path = details ? "places/" + input + "?sessionToken=" + token : "places:autocomplete";
  try {
    const response = await fetch("https://places.googleapis.com/v1/" + path, {
      method: details ? "GET" : "POST",
      cache: "no-store",
      signal: AbortSignal.timeout(8000),
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": key,
        "X-Goog-FieldMask": details ? "id,formattedAddress,location" :
          "suggestions.placePrediction.placeId,suggestions.placePrediction.text.text",
      },
      body: details ? undefined : JSON.stringify({
        input: input.trim(), sessionToken: token, includedRegionCodes: ["ae"],
      }),
    });
    if (response.ok) return Response.json(await response.json(), {
      headers: { "Cache-Control": "private, no-store" },
    });
  } catch {
    // Keep upstream errors and key configuration on the server.
  }
  return Response.json({ error: "Search unavailable" }, { status: 502 });
}
