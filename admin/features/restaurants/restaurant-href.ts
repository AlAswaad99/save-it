export function restaurantHref({
  query,
  status,
  page,
}: {
  query: string;
  status: string;
  page: number;
}): string {
  const params = new URLSearchParams();
  const trimmed = query.trim();
  if (trimmed) {
    params.set("q", trimmed);
  }
  if (status === "active" || status === "suspended") {
    params.set("status", status);
  }
  if (page > 1) {
    params.set("page", String(page));
  }
  const search = params.toString();
  return search ? `/restaurants?${search}` : "/restaurants";
}
