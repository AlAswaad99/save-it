"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { Button } from "@/components/ui/button";
import { codeInMessage } from "@/lib/format";
import { messageForCode } from "@/lib/errors";
import { createClient } from "@/lib/supabase/client";

const reasons = [
  { value: "sold_out", label: "Sold out" },
  { value: "closing_early", label: "Closing early" },
  { value: "customer_request", label: "Customer request" },
  { value: "other", label: "Other" },
];

export function CancelOrderForm({ orderId }: { orderId: string }) {
  const router = useRouter();
  const [reason, setReason] = useState("customer_request");
  const [note, setNote] = useState("");
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function cancelOrder() {
    setError(null);
    if (reason === "other" && note.trim() === "") {
      setError(messageForCode("SI040"));
      return;
    }
    const supabase = createClient();
    if (!supabase) {
      setError("Supabase is not configured for this deployment.");
      return;
    }
    setPending(true);
    const { error: rpcError } = await supabase.rpc("cancel_order", {
      order_id: orderId,
      reason,
      note: note.trim() || null,
    });
    setPending(false);
    if (rpcError) {
      setError(messageForCode(codeInMessage(rpcError.message)));
      return;
    }
    router.refresh();
  }

  return (
    <form
      className="mt-6 border-t border-border pt-5"
      onSubmit={(event) => {
        event.preventDefault();
        void cancelOrder();
      }}
    >
      <h2 className="text-sm font-semibold">Cancel order</h2>
      <label className="mt-3 block text-sm" htmlFor="cancel-reason">
        Reason (required)
      </label>
      <select
        id="cancel-reason"
        value={reason}
        onChange={(event) => setReason(event.target.value)}
        className="mt-1 h-10 w-full rounded-xl border border-input bg-card px-3 text-sm"
      >
        {reasons.map((item) => (
          <option key={item.value} value={item.value}>
            {item.label}
          </option>
        ))}
      </select>
      <label className="mt-3 block text-sm" htmlFor="cancel-note">
        Details {reason === "other" ? "(required)" : "(optional)"}
      </label>
      <textarea
        id="cancel-note"
        value={note}
        onChange={(event) => setNote(event.target.value)}
        required={reason === "other"}
        rows={3}
        placeholder="Add a note for the customer"
        className="mt-1 w-full rounded-xl border border-input bg-card px-3 py-2 text-sm outline-none focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50"
      />
      <p className="mt-2 text-xs leading-5 text-muted-foreground">
        Options: Sold out, Closing early, Customer request, Other. The customer is notified with
        the reason. Stock returns if the window is still open.
      </p>
      {error ? <p className="mt-2 text-sm text-destructive">{error}</p> : null}
      <Button
        type="submit"
        disabled={pending}
        className="mt-4 h-10 rounded-xl bg-destructive px-4 text-white hover:bg-destructive/90"
      >
        {pending ? "Cancelling…" : "Cancel order"}
      </Button>
    </form>
  );
}
