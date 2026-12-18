"use client";

import { useRouter } from "next/navigation";
import { useRef, useState } from "react";
import { createClient } from "@/lib/supabase/client";

export function RestaurantStatusAction({ id, name, status }: {
  id: string; name: string; status: "active" | "suspended";
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  const router = useRouter();
  const suspend = status === "active";
  const label = suspend ? "Suspend" : "Reactivate";

  async function confirm() {
    setBusy(true);
    setFailed(false);
    try {
      const result = await createClient()?.rpc("admin_set_restaurant_status", {
        restaurant_id: id, status: suspend ? "suspended" : "active",
      });
      if (!result || result.error) throw new Error();
      dialog.current?.close();
      router.refresh();
    } catch {
      setFailed(true);
    } finally {
      setBusy(false);
    }
  }

  return <>
    <button className={suspend ? "font-semibold text-destructive" : "font-semibold text-primary"}
      onClick={() => { setFailed(false); dialog.current?.showModal(); }}>{label}</button>
    <dialog ref={dialog} aria-labelledby={"confirm-" + id}
      className="m-auto max-w-md space-y-4 rounded-2xl bg-card p-6 text-card-foreground backdrop:bg-black/40">
      <h2 id={"confirm-" + id} className="text-lg font-semibold">{label} {name}?</h2>
      <p>{suspend
        ? "The restaurant will disappear from Explore. Existing reservations can still be collected."
        : "The restaurant can publish listings and appear in Explore again."}</p>
      {failed && <p role="alert" className="text-destructive">Could not update the status. Try again.</p>}
      <div className="flex justify-end gap-4">
        <button disabled={busy} onClick={() => dialog.current?.close()}>Cancel</button>
        <button disabled={busy} onClick={confirm}
          className={"rounded-xl px-4 py-2 font-semibold text-white " + (suspend ? "bg-destructive" : "bg-primary")}>
          {busy ? "Saving…" : label}
        </button>
      </div>
    </dialog>
  </>;
}
