import { type LucideIcon } from "lucide-react";
export default function StatCard({ label, value, detail, icon: Icon, tone = "teal" }: { label: string; value: string | number; detail: string; icon: LucideIcon; tone?: "teal" | "red" | "amber" | "orange" }) {
  const tones = { teal: "bg-teal-50 text-teal-700", red: "bg-red-50 text-red-700", amber: "bg-amber-50 text-amber-700", orange: "bg-orange-50 text-orange-700" };
  return <section className="panel p-5"><div className="flex items-start justify-between"><div><p className="text-sm font-semibold text-[#667b80]">{label}</p><p className="mt-2 text-3xl font-bold tracking-tight">{value}</p></div><div className={`rounded-md p-2.5 ${tones[tone]}`}><Icon size={21} /></div></div><p className="mt-3 text-xs text-[#667b80]">{detail}</p></section>;
}
