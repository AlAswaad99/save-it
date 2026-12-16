"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Dialog } from "@base-ui/react/dialog";
import { Button } from "@/components/ui/button";
import { codeInMessage } from "@/lib/format";
import { messageForCode } from "@/lib/errors";
import { createClient } from "@/lib/supabase/client";

export function CustomerStatusButton({
  userId,
  name,
  status,
}: {
  userId: string;
  name: string;
  status: "active" | "warned" | "suspended";
}) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const lifting = status === "suspended";
  const action = lifting ? "lift" : "suspend";

  async function confirm() {
    setError(null);
    const supabase = createClient();
    if (!supabase) {
      setError("Supabase is not configured for this deployment.");
      return;
    }
    setPending(true);
    const { error: rpcError } = await supabase.rpc("admin_set_customer_status", {
      user_id: userId,
      action,
    });
    setPending(false);
    if (rpcError) {
      setError(messageForCode(codeInMessage(rpcError.message)));
      return;
    }
    setOpen(false);
    router.refresh();
  }

  return (
    <Dialog.Root
      open={open}
      onOpenChange={(next) => {
        if (!next) {
          setError(null);
        }
        setOpen(next);
      }}
    >
      <Dialog.Trigger
        className={
          lifting
            ? "inline-flex h-10 items-center rounded-xl bg-primary px-4 text-sm font-medium text-primary-foreground"
            : "inline-flex h-10 items-center rounded-xl bg-destructive px-4 text-sm font-medium text-white"
        }
      >
        {lifting ? "Lift suspension" : "Suspend"}
      </Dialog.Trigger>
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-[#1c1b19]/48" />
        <Dialog.Popup className="fixed top-1/2 left-1/2 z-50 w-[min(440px,calc(100vw-2rem))] -translate-x-1/2 -translate-y-1/2 rounded-[28px] bg-card p-6 shadow-[0_12px_32px_rgba(28,27,25,0.18)]">
          <Dialog.Title className="text-xl font-semibold">
            {lifting ? `Lift suspension for ${name}?` : `Suspend ${name}?`}
          </Dialog.Title>
          <Dialog.Description className="mt-3 text-sm leading-6 text-muted-foreground">
            {lifting
              ? "They will be able to reserve again. Past no-shows stay on record, but only no-shows from this moment count towards a new suspension."
              : "They will not be able to reserve until an admin lifts the suspension."}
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
              onClick={() => void confirm()}
              className={
                lifting
                  ? "h-10 rounded-xl px-4"
                  : "h-10 rounded-xl bg-destructive px-4 text-white hover:bg-destructive/90"
              }
            >
              {pending ? "Saving…" : lifting ? "Lift suspension" : "Suspend"}
            </Button>
          </div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
}
