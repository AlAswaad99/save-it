import { Suspense, type ReactNode } from "react";
import { Sidebar } from "@/components/sidebar";
import { DashboardFrame } from "@/app/(dashboard)/dashboard-frame";

export const instant = false;

export default function DashboardLayout({ children }: { children: ReactNode }) {
  return (
    <div className="flex min-h-screen bg-background">
      <Sidebar />
      <Suspense fallback={<DashboardFallback />}>
        <DashboardFrame>{children}</DashboardFrame>
      </Suspense>
    </div>
  );
}

function DashboardFallback() {
  return (
    <div className="flex min-w-0 flex-1 flex-col">
      <div className="h-16" />
      <p className="px-8 text-sm text-muted-foreground">Loading…</p>
    </div>
  );
}
