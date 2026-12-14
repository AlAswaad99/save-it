"use client";

import { type FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { CircleX } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { isActiveAdmin } from "@/lib/admin-access";
import { createClient } from "@/lib/supabase/client";

export function LoginForm() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError(null);
    const form = new FormData(event.currentTarget);
    const email = String(form.get("email") ?? "").trim();
    const password = String(form.get("password") ?? "");
    const supabase = createClient();
    if (!supabase) {
      setError("Supabase is not configured for this deployment.");
      return;
    }

    setPending(true);
    const { data, error: signInError } = await supabase.auth.signInWithPassword({
      email,
      password,
    });
    if (signInError || !data.user) {
      setPending(false);
      const banned = /banned/i.test(signInError?.message ?? "");
      setError(
        banned ? "This account cannot sign in to admin." : "Incorrect email or password.",
      );
      return;
    }

    const { data: profile } = await supabase
      .from("profiles")
      .select("role, is_active")
      .eq("id", data.user.id)
      .maybeSingle();
    if (
      !isActiveAdmin({
        profile,
        appMetadata: data.user.app_metadata,
      })
    ) {
      await supabase.auth.signOut();
      setPending(false);
      setError("This account cannot sign in to admin.");
      return;
    }

    router.push("/restaurants");
    router.refresh();
  }

  return (
    <div className="w-full max-w-md rounded-[20px] bg-card px-8 py-7 shadow-[0_12px_32px_rgba(28,27,25,0.12)]">
      <h1 className="text-2xl font-semibold tracking-tight">Log in</h1>
      {error ? (
        <p className="mt-4 flex items-center gap-2 rounded-xl bg-[#fbe7ea] px-3 py-2 text-sm text-[#b4233c]">
          <CircleX className="size-4 shrink-0" aria-hidden />
          {error}
        </p>
      ) : null}
      <form onSubmit={onSubmit} className="mt-5 space-y-4">
        <div className="space-y-2">
          <Label htmlFor="email">Email</Label>
          <Input
            id="email"
            name="email"
            type="email"
            required
            autoComplete="username"
            className="h-10 rounded-xl"
          />
        </div>
        <div className="space-y-2">
          <Label htmlFor="password">Password</Label>
          <Input
            id="password"
            name="password"
            type="password"
            required
            autoComplete="current-password"
            className="h-10 rounded-xl"
          />
        </div>
        <Button type="submit" disabled={pending} className="h-11 w-full rounded-xl">
          {pending ? "Signing in…" : "Log in"}
        </Button>
      </form>
      <p className="mt-4 text-center text-sm text-muted-foreground">
        No self sign-up. Admin accounts are added by another admin.
      </p>
    </div>
  );
}
