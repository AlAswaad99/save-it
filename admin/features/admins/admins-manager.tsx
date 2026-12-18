"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Plus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { callAdminFunction } from "@/lib/admin-functions";
import { temporaryPassword } from "@/lib/temporary-password";

import { AddAdminDialog, DeactivateDialog, ResetDialog } from "./admin-dialogs";

export type AdminRow = {
  id: string;
  full_name: string | null;
  email: string | null;
  is_active: boolean;
};

export function AdminsManager({
  admins,
  currentUserId,
}: {
  admins: AdminRow[];
  currentUserId: string;
}) {
  const router = useRouter();
  const [addOpen, setAddOpen] = useState(false);
  const [password, setPassword] = useState("");
  const [deactivateTarget, setDeactivateTarget] = useState<AdminRow | null>(null);
  const [resetResult, setResetResult] = useState<{ name: string; password: string } | null>(
    null,
  );
  const [rowError, setRowError] = useState<string | null>(null);
  const [pendingId, setPendingId] = useState<string | null>(null);

  function openAdd() {
    setPassword(temporaryPassword());
    setAddOpen(true);
  }

  async function resetPassword(admin: AdminRow) {
    setRowError(null);
    setPendingId(admin.id);
    const result = await callAdminFunction("admin-reset-password", { user_id: admin.id });
    setPendingId(null);
    if (result.error || !result.password) {
      setRowError(result.error ?? "You cannot do that.");
      return;
    }
    setResetResult({
      name: admin.full_name?.trim() || admin.email || "this admin",
      password: result.password,
    });
  }

  return (
    <div>
      <div className="flex items-center justify-between gap-4">
        <h1 className="text-3xl font-semibold tracking-tight">Admins</h1>
        <Button type="button" className="h-10 rounded-xl px-4" onClick={openAdd}>
          <Plus className="size-4" aria-hidden />
          Add admin
        </Button>
      </div>
      {rowError ? <p className="mt-4 text-sm text-destructive">{rowError}</p> : null}
      <div className="mt-6 overflow-hidden rounded-[20px] border border-border bg-card">
        <table className="w-full text-left text-sm">
          <thead className="text-xs tracking-wide text-muted-foreground uppercase">
            <tr className="border-b border-border">
              <th className="px-4 py-3 font-medium">Name</th>
              <th className="px-4 py-3 font-medium">Email</th>
              <th className="px-4 py-3 font-medium">Status</th>
              <th className="px-4 py-3 font-medium">Actions</th>
            </tr>
          </thead>
          <tbody>
            {admins.map((admin) => {
              const mine = admin.id === currentUserId;
              const name = admin.full_name?.trim() || "Unnamed admin";
              return (
                <tr key={admin.id} className="border-b border-border last:border-0">
                  <td className="px-4 py-3 font-semibold">
                    {name}
                    {mine ? <span className="font-normal text-muted-foreground"> (you)</span> : null}
                  </td>
                  <td className="px-4 py-3">{admin.email}</td>
                  <td className="px-4 py-3">
                    <Status active={admin.is_active} />
                  </td>
                  <td className="px-4 py-3">
                    {mine || !admin.is_active ? (
                      <span className="text-muted-foreground">–</span>
                    ) : (
                      <span className="flex gap-4">
                        <button
                          type="button"
                          className="font-semibold text-primary disabled:opacity-50"
                          disabled={pendingId === admin.id}
                          onClick={() => void resetPassword(admin)}
                        >
                          Reset password
                        </button>
                        <button
                          type="button"
                          className="font-semibold text-destructive"
                          onClick={() => setDeactivateTarget(admin)}
                        >
                          Deactivate
                        </button>
                      </span>
                    )}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      <AddAdminDialog
        open={addOpen}
        password={password}
        onOpenChange={setAddOpen}
        onCreated={() => router.refresh()}
      />
      <DeactivateDialog
        admin={deactivateTarget}
        onClose={() => setDeactivateTarget(null)}
        onDone={() => {
          setDeactivateTarget(null);
          router.refresh();
        }}
      />
      <ResetDialog result={resetResult} onClose={() => setResetResult(null)} />
    </div>
  );
}

function Status({ active }: { active: boolean }) {
  if (active) {
    return (
      <span className="inline-flex rounded-full bg-[#e4f0e2] px-2.5 py-1 text-xs font-semibold tracking-wide text-[#2e6b3a]">
        Active
      </span>
    );
  }
  return (
    <span className="inline-flex rounded-full bg-[#ece9e4] px-2.5 py-1 text-xs font-semibold tracking-wide text-[#55504a]">
      Deactivated
    </span>
  );
}
