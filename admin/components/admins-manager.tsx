"use client";

import { type FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { Dialog } from "@base-ui/react/dialog";
import { Copy, Plus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { callAdminFunction } from "@/lib/admin-functions";
import { temporaryPassword } from "@/lib/temporary-password";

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

function AddAdminDialog({
  open,
  password,
  onOpenChange,
  onCreated,
}: {
  open: boolean;
  password: string;
  onOpenChange: (open: boolean) => void;
  onCreated: () => void;
}) {
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const [copied, setCopied] = useState(false);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    const form = new FormData(event.currentTarget);
    const fullName = String(form.get("name") ?? "").trim();
    const email = String(form.get("email") ?? "").trim();
    setPending(true);
    const result = await callAdminFunction("admin-create-admin", {
      action: "create",
      full_name: fullName,
      email,
      password,
    });
    setPending(false);
    if (result.error) {
      setError(result.error);
      return;
    }
    onOpenChange(false);
    onCreated();
  }

  return (
    <Dialog.Root
      open={open}
      onOpenChange={(next) => {
        if (!next) {
          setError(null);
          setCopied(false);
        }
        onOpenChange(next);
      }}
    >
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(480px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">Add admin</Dialog.Title>
          <form onSubmit={onSubmit} className="mt-4 space-y-4">
            <div className="space-y-2">
              <Label htmlFor="admin-name">Name</Label>
              <Input id="admin-name" name="name" required className="h-10 rounded-xl" />
            </div>
            <div className="space-y-2">
              <Label htmlFor="admin-email">Email</Label>
              <Input
                id="admin-email"
                name="email"
                type="email"
                required
                autoComplete="off"
                className="h-10 rounded-xl"
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="admin-password">Temporary password</Label>
              <div className="flex h-10 items-center gap-2 rounded-xl border border-input px-3">
                <input
                  id="admin-password"
                  readOnly
                  value={password}
                  className="min-w-0 flex-1 bg-transparent font-mono text-sm outline-none"
                />
                <button
                  type="button"
                  className="inline-flex items-center gap-1 text-sm font-semibold text-primary"
                  onClick={() => {
                    void navigator.clipboard.writeText(password);
                    setCopied(true);
                  }}
                >
                  <Copy className="size-4" aria-hidden />
                  {copied ? "Copied" : "Copy"}
                </button>
              </div>
              <p className="text-xs text-muted-foreground">
                Share the temporary password with the new admin securely. All admins have the same
                access.
              </p>
            </div>
            {error ? <p className="text-sm text-destructive">{error}</p> : null}
            <div className="flex justify-end gap-2">
              <Dialog.Close
                type="button"
                className="h-10 rounded-xl border border-border px-4 text-sm font-semibold"
              >
                Cancel
              </Dialog.Close>
              <Button type="submit" disabled={pending} className="h-10 rounded-xl px-4">
                {pending ? "Adding…" : "Add admin"}
              </Button>
            </div>
          </form>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}

function DeactivateDialog({
  admin,
  onClose,
  onDone,
}: {
  admin: AdminRow | null;
  onClose: () => void;
  onDone: () => void;
}) {
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);
  const name = admin?.full_name?.trim() || admin?.email || "this admin";

  async function deactivate() {
    if (!admin) {
      return;
    }
    setError(null);
    setPending(true);
    const result = await callAdminFunction("admin-create-admin", {
      action: "deactivate",
      user_id: admin.id,
    });
    setPending(false);
    if (result.error) {
      setError(result.error);
      return;
    }
    onDone();
  }

  return (
    <Dialog.Root
      open={admin !== null}
      onOpenChange={(next) => {
        if (!next) {
          setError(null);
          onClose();
        }
      }}
    >
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(480px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">Deactivate {name}?</Dialog.Title>
          <Dialog.Description className="mt-2 text-sm text-muted-foreground">
            They will not be able to log in. This does not delete their account.
          </Dialog.Description>
          {error ? <p className="mt-3 text-sm text-destructive">{error}</p> : null}
          <div className="mt-6 flex justify-end gap-2">
            <Dialog.Close
              type="button"
              className="h-10 rounded-xl border border-border px-4 text-sm font-semibold"
            >
              Cancel
            </Dialog.Close>
            <Button
              type="button"
              disabled={pending}
              className="h-10 rounded-xl bg-destructive px-4 text-white hover:bg-destructive/90"
              onClick={() => void deactivate()}
            >
              {pending ? "Deactivating…" : "Deactivate"}
            </Button>
          </div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}

function ResetDialog({
  result,
  onClose,
}: {
  result: { name: string; password: string } | null;
  onClose: () => void;
}) {
  const [copied, setCopied] = useState(false);

  return (
    <Dialog.Root
      open={result !== null}
      onOpenChange={(next) => {
        if (!next) {
          setCopied(false);
          onClose();
        }
      }}
    >
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(480px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">
            Reset password for {result?.name}
          </Dialog.Title>
          <Dialog.Description className="mt-2 text-sm text-muted-foreground">
            A new temporary password has been generated.
          </Dialog.Description>
          <div className="mt-4 space-y-2">
            <p className="text-sm font-semibold">Temporary password</p>
            <div className="flex h-10 items-center gap-2 rounded-xl bg-[#f7f3ec] px-3">
              <span className="min-w-0 flex-1 font-mono text-sm">{result?.password}</span>
              <button
                type="button"
                className="inline-flex items-center gap-1 text-sm font-semibold text-primary"
                onClick={() => {
                  if (!result) {
                    return;
                  }
                  void navigator.clipboard.writeText(result.password);
                  setCopied(true);
                }}
              >
                <Copy className="size-4" aria-hidden />
                {copied ? "Copied" : "Copy"}
              </button>
            </div>
            <p className="text-xs text-muted-foreground">
              Share it securely. They should change it after logging in.
            </p>
          </div>
          <div className="mt-6 flex justify-end">
            <Dialog.Close
              type="button"
              className="h-10 rounded-xl bg-primary px-4 text-sm font-semibold text-primary-foreground"
            >
              Done
            </Dialog.Close>
          </div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}
