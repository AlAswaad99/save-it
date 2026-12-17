import { places } from "@/lib/places";

export async function POST(request: Request) {
  const body = await request.json().catch(() => null);
  return places(body?.input, body?.sessionToken);
}
