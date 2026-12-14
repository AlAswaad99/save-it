/** An admin session is an active admin profile. A role claim, when present, must agree. */
export function isActiveAdmin(input: {
  profile: { role: string; is_active: boolean } | null;
  appMetadata?: object | null;
}): boolean {
  if (!input.profile || input.profile.role !== "admin" || !input.profile.is_active) {
    return false;
  }
  const metadata = input.appMetadata as { role?: unknown; user_role?: unknown } | null | undefined;
  const claim = metadata?.role ?? metadata?.user_role;
  return claim == null || claim === "admin";
}
