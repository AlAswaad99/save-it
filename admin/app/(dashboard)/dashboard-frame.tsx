import type { ReactNode } from "react";
import { AccountMenu } from "@/components/account-menu";
import { requireAdmin } from "@/lib/require-admin";

export async function DashboardFrame({ children }: { children: ReactNode }) {
  const { profile } = await requireAdmin();

  return (
    <div className="flex min-w-0 flex-1 flex-col">
      <header className="flex h-16 items-center justify-end px-8">
        <AccountMenu name={profile.full_name} email={profile.email} />
      </header>
      <main className="flex-1 px-8 pb-8">{children}</main>
    </div>
  );
}
