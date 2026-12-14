"use client";

import Image from "next/image";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { ClipboardList, Shield, Store, Users, type LucideIcon } from "lucide-react";
import { cn } from "cn";

const items: { href: string; label: string; icon: LucideIcon; ready: boolean }[] = [
  { href: "/restaurants", label: "Restaurants", icon: Store, ready: true },
  { href: "/orders", label: "Orders", icon: ClipboardList, ready: false },
  { href: "/customers", label: "Customers", icon: Users, ready: false },
  { href: "/admins", label: "Admins", icon: Shield, ready: true },
];

export function Sidebar() {
  const pathname = usePathname();

  return (
    <aside className="flex w-[248px] shrink-0 flex-col border-r border-sidebar-border bg-sidebar px-4 py-5">
      <div className="flex items-center gap-2 px-2">
        <Image
          src="/save-it-logo.png"
          alt=""
          width={839}
          height={1200}
          className="h-10 w-auto"
          style={{ width: "auto", height: "2.5rem" }}
        />
        <p className="text-base font-semibold tracking-tight">Save It Admin</p>
      </div>
      <nav className="mt-8 flex flex-col gap-1">
        {items.map((item) => {
          const active = item.ready && pathname.startsWith(item.href);
          const className = cn(
            "flex h-10 items-center gap-3 rounded-xl px-3 text-sm font-semibold",
            active
              ? "bg-accent text-accent-foreground"
              : "text-foreground",
            item.ready && !active && "hover:bg-accent/70",
            !item.ready && "cursor-default text-muted-foreground",
          );
          const icon = <item.icon className="size-4" aria-hidden />;
          if (!item.ready) {
            return (
              <span key={item.href} className={className}>
                {icon}
                {item.label}
              </span>
            );
          }
          return (
            <Link key={item.href} href={item.href} className={className} aria-current={active ? "page" : undefined}>
              {icon}
              {item.label}
            </Link>
          );
        })}
      </nav>
    </aside>
  );
}
