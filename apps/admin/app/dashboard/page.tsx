"use client";

import { useEffect, useState } from "react";
import { BellRing, FileWarning, Siren, Users } from "lucide-react";
import PageHeader from "@/components/PageHeader";
import StatCard from "@/components/StatCard";
import { fetchJson } from "@/lib/api";
import Link from "next/link";

type Summary = { activeAlerts?: number; pendingReports?: number; openSos?: number; users?: number };

export default function Dashboard() {
  const [summary, setSummary] = useState<Summary>({});
  const [online, setOnline] = useState(true);

  useEffect(() => {
    fetchJson<Summary>("/analytics/summary").then((data) => {
      if (data) setSummary(data);
      else setOnline(false);
    });
  }, []);

  return (
    <>
      <PageHeader
        title="Command overview"
        description={
          online
            ? "Live operational indicators across EthioAlert."
            : "API unavailable — indicators will appear when the service reconnects."
        }
      />
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Active alerts" value={summary.activeAlerts ?? "—"} detail="Published alerts requiring monitoring" icon={BellRing} tone="red" />
        <StatCard label="Pending reports" value={summary.pendingReports ?? "—"} detail="Reports awaiting moderation" icon={FileWarning} tone="amber" />
        <StatCard label="Open SOS" value={summary.openSos ?? "—"} detail="Incidents currently active" icon={Siren} tone="orange" />
        <StatCard label="Registered users" value={summary.users ?? "—"} detail="All platform accounts" icon={Users} />
      </div>
      <section className="panel mt-6 p-5">
        <h2 className="font-bold">Quick actions</h2>
        <div className="mt-4 grid gap-4 md:grid-cols-3">
          {[
            ["/dashboard/alerts/new", "Create & publish alerts", "Draft, verify, and release public notices."],
            ["/dashboard/reports", "Moderate reports", "Accept, escalate, or dismiss community reports."],
            ["/dashboard/sos", "Handle SOS", "Resolve active emergency requests."],
          ].map(([href, title, text]) => (
            <Link key={href} href={href} className="rounded-md border border-[#dce7e8] p-4 transition hover:border-[#0d6b6d] hover:bg-[#f7fbfb]">
              <p className="font-semibold">{title}</p>
              <p className="mt-1 text-sm text-[#667b80]">{text}</p>
            </Link>
          ))}
        </div>
      </section>
    </>
  );
}
