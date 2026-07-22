import clsx from "clsx";

const tones: Record<string, string> = {
  active: "bg-red-100 text-red-800",
  critical: "bg-red-100 text-red-800",
  high: "bg-orange-100 text-orange-800",
  medium: "bg-amber-100 text-amber-900",
  low: "bg-sky-100 text-sky-800",
  information: "bg-slate-100 text-slate-700",
  pending: "bg-amber-100 text-amber-800",
  pending_verification: "bg-amber-100 text-amber-800",
  review: "bg-amber-100 text-amber-800",
  warning: "bg-orange-100 text-orange-800",
  draft: "bg-slate-100 text-slate-700",
  verified: "bg-emerald-100 text-emerald-800",
  published: "bg-emerald-100 text-emerald-800",
  resolved: "bg-slate-100 text-slate-700",
  inactive: "bg-slate-100 text-slate-700",
  expired: "bg-slate-100 text-slate-700",
  archived: "bg-slate-100 text-slate-700",
};

export default function StatusBadge({ status }: { status: string }) {
  const key = status.toLowerCase();
  const label = status.replaceAll("_", " ");
  return (
    <span
      className={clsx(
        "inline-flex rounded-full px-2 py-0.5 text-xs font-semibold capitalize",
        tones[key] || "bg-teal-100 text-teal-800",
      )}
    >
      {label}
    </span>
  );
}
