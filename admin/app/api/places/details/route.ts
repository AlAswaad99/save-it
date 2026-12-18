import { places } from "@/lib/places";

export async function GET(request: Request) {
  const params = new URL(request.url).searchParams;
  return places(params.get("placeId"), params.get("sessionToken"), true);
}
