import Image from "next/image";
import { LoginForm } from "@/components/login-form";

export default function LoginPage() {
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-8 bg-background p-6">
      <div className="flex items-center gap-3">
        <Image
          src="/save-it-logo.png"
          alt=""
          width={839}
          height={1200}
          priority
          className="h-12 w-auto"
          style={{ width: "auto", height: "3rem" }}
        />
        <p className="text-2xl font-semibold tracking-tight">Save It Admin</p>
      </div>
      <LoginForm />
    </main>
  );
}
