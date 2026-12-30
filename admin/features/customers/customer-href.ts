const statuses = ["all", "active", "warned", "suspended"] as const;

export function customerHref({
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
  if (statuses.includes(status as (typeof statuses)[number]) && status !== "all") {
    params.set("status", status);
  }
  if (page > 1) {
    params.set("page", String(page));
  }
  const search = params.toString();
  return search ? `/customers?${search}` : "/customers";
}
