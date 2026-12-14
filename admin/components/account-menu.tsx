"use client";

import { type FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { Dialog } from "@base-ui/react/dialog";
import { Menu } from "@base-ui/react/menu";
import { ChevronDown, KeyRound, LogOut } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { createClient } from "@/lib/supabase/client";

export function AccountMenu({
  name,
  email,
}: {
  name: string | null;
  email: string | null;
}) {
  const router = useRouter();
  const [passwordOpen, setPasswordOpen] = useState(false);
  const label = name?.trim() || email || "Admin";

  async function logOut() {
    const supabase = createClient();
    if (supabase) {
      await supabase.auth.signOut();
    }
    router.push("/login");
    router.refresh();
  }

  return (
    <>
      <Menu.Root>
        <Menu.Trigger className="flex h-10 items-center gap-2 rounded-full px-1.5 text-sm font-semibold hover:bg-accent">
          <span className="flex size-8 items-center justify-center rounded-full bg-accent text-xs font-semibold text-accent-foreground">
            {initials(name, email)}
          </span>
          {label}
          <ChevronDown className="size-4 text-muted-foreground" aria-hidden />
        </Menu.Trigger>
        <Menu.Portal>
          <Menu.Positioner side="bottom" align="end" sideOffset={8}>
            <Menu.Popup className="z-50 w-64 rounded-[20px] bg-card p-2 text-sm shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
              <div className="border-b border-border px-3 py-2">
                <p className="font-semibold">{label}</p>
                <p className="truncate text-muted-foreground">{email}</p>
              </div>
              <Menu.Item
                className="mt-1 flex w-full cursor-pointer items-center gap-2 rounded-lg px-3 py-2 outline-none data-[highlighted]:bg-accent"
                onClick={() => setPasswordOpen(true)}
              >
                <KeyRound className="size-4" aria-hidden />
                Change password
              </Menu.Item>
              <Menu.Item
                className="flex w-full cursor-pointer items-center gap-2 rounded-lg px-3 py-2 outline-none data-[highlighted]:bg-accent"
                onClick={() => void logOut()}
              >
                <LogOut className="size-4" aria-hidden />
                Log out
              </Menu.Item>
            </Menu.Popup>
          </Menu.Positioner>
        </Menu.Portal>
      </Menu.Root>
      <ChangePasswordDialog
        open={passwordOpen}
        onOpenChange={setPasswordOpen}
        email={email}
      />
    </>
  );
}

function ChangePasswordDialog({
  open,
  onOpenChange,
  email,
}: {
  open: boolean;
  onOpenChange: (open: boolean) => void;
  email: string | null;
}) {
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    const form = new FormData(event.currentTarget);
    const current = String(form.get("current") ?? "");
    const next = String(form.get("next") ?? "");
    const confirm = String(form.get("confirm") ?? "");
    if (next.length < 12) {
      setError("At least 12 characters.");
      return;
    }
    if (next !== confirm) {
      setError("The new passwords do not match.");
      return;
    }
    if (!email) {
      setError("This account has no email.");
      return;
    }

    const supabase = createClient();
    if (!supabase) {
      setError("Supabase is not configured for this deployment.");
      return;
    }

    setPending(true);
    const { error: currentError } = await supabase.auth.signInWithPassword({
      email,
      password: current,
    });
    if (currentError) {
      setPending(false);
      setError("Incorrect current password.");
      return;
    }
    const { error: updateError } = await supabase.auth.updateUser({ password: next });
    setPending(false);
    if (updateError) {
      setError(updateError.message);
      return;
    }
    onOpenChange(false);
    event.currentTarget.reset();
  }

  return (
    <Dialog.Root
      open={open}
      onOpenChange={(nextOpen) => {
        if (!nextOpen) {
          setError(null);
        }
        onOpenChange(nextOpen);
      }}
    >
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(480px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">Change password</Dialog.Title>
          <form onSubmit={onSubmit} className="mt-4 space-y-4">
            <div className="space-y-2">
              <Label htmlFor="current-password">Current password</Label>
              <Input
                id="current-password"
                name="current"
                type="password"
                required
                autoComplete="current-password"
                className="h-10 rounded-xl"
              />
            </div>
            <div className="space-y-2">
              <Label htmlFor="new-password">New password</Label>
              <Input
                id="new-password"
                name="next"
                type="password"
                required
                minLength={12}
                autoComplete="new-password"
                className="h-10 rounded-xl"
              />
              <p className="text-xs text-muted-foreground">At least 12 characters</p>
            </div>
            <div className="space-y-2">
              <Label htmlFor="confirm-password">Confirm new password</Label>
              <Input
                id="confirm-password"
                name="confirm"
                type="password"
                required
                minLength={12}
                autoComplete="new-password"
                className="h-10 rounded-xl"
              />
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
                {pending ? "Saving…" : "Save"}
              </Button>
            </div>
          </form>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}

function initials(name: string | null, email: string | null): string {
  const parts = (name ?? "").trim().split(/\s+/).filter((part) => part.length > 0);
  const first = parts[0];
  const second = parts[1];
  if (first && second && first[0] && second[0]) {
    return `${first[0]}${second[0]}`.toUpperCase();
  }
  if (first && first.length > 0) {
    return first.slice(0, 2).toUpperCase();
  }
  return (email ?? "AD").slice(0, 2).toUpperCase();
}
