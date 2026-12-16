import { CircleCheck, Clock, Lock, TriangleAlert, X } from "lucide-react";

const labels: Record<string, string> = {
  active: "Active",
  warned: "Warned",
  suspended: "Suspended",
  reserved: "Reserved",
  collected: "Collected",
  cancelled: "Cancelled",
  expired: "Expired",
};

const tones: Record<string, string> = {
  active: "bg-[#e4f0e2] text-[#2e6b3a]",
  warned: "bg-[#fbf3d5] text-[#8a6116]",
  suspended: "bg-[#fbe7ea] text-[#b4233c]",
  reserved: "bg-[#fbf3d5] text-[#8a6116]",
  collected: "bg-[#e4f0e2] text-[#2e6b3a]",
  cancelled: "bg-[#fbe7ea] text-[#b4233c]",
  expired: "bg-[#efeae1] text-[#6b635c]",
};

export function StatusPill({ status }: { status: string }) {
  const tone = tones[status] ?? "bg-[#efeae1] text-[#6b635c]";
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-xs font-semibold tracking-wide uppercase ${tone}`}
    >
      <StatusIcon status={status} />
      {labels[status] ?? status}
    </span>
  );
}

function StatusIcon({ status }: { status: string }) {
  if (status === "suspended") {
    return <Lock className="size-3" aria-hidden />;
  }
  if (status === "warned") {
    return <TriangleAlert className="size-3" aria-hidden />;
  }
  if (status === "reserved") {
    return <Clock className="size-3" aria-hidden />;
  }
  if (status === "collected") {
    return <CircleCheck className="size-3" aria-hidden />;
  }
  if (status === "cancelled" || status === "expired") {
    return <X className="size-3" aria-hidden />;
  }
  if (status === "active") {
    return null;
  }
  return <Clock className="size-3" aria-hidden />;
}
