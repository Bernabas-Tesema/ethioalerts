"use client";

import { useEffect, useState } from "react";
import PageHeader from "@/components/PageHeader";
import StatCard from "@/components/StatCard";
import { fetchJson } from "@/lib/api";
import { BellRing, FileWarning, Siren, Users } from "lucide-react";
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Legend,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";

type Region = { name: string; alerts: number; reports: number };
type Summary = {
  activeAlerts?: number;
  pendingReports?: number;
  openSos?: number;
  users?: number;
};

const fallback: Region[] = [
  { name: "Addis Ababa", alerts: 0, reports: 0 },
  { name: "Oromia", alerts: 0, reports: 0 },
  { name: "Amhara", alerts: 0, reports: 0 },
  { name: "Tigray", alerts: 0, reports: 0 },
];

const PIE_COLORS = ["#c33c32", "#e59a23", "#0d6b6d", "#27825b", "#4f6bed", "#8b5cf6", "#64748b"];

export default function AnalyticsPage() {
  const [regions, setRegions] = useState<Region[]>(fallback);
  const [summary, setSummary] = useState<Summary>({});

  useEffect(() => {
    fetchJson<Region[]>("/analytics/regions").then((x) => {
      if (Array.isArray(x) && x.length) setRegions(x);
    });
    fetchJson<Summary>("/analytics/summary").then((x) => {
      if (x) setSummary(x);
    });
  }, []);

  const pieData = [
    { name: "Active alerts", value: summary.activeAlerts ?? 0 },
    { name: "Pending reports", value: summary.pendingReports ?? 0 },
    { name: "Open SOS", value: summary.openSos ?? 0 },
    { name: "Users", value: summary.users ?? 0 },
  ].filter((d) => d.value > 0);

  const chartRegions = regions.map((r) => ({
    name: r.name.length > 12 ? `${r.name.slice(0, 11)}…` : r.name,
    fullName: r.name,
    alerts: r.alerts,
    users: r.reports,
  }));

  return (
    <>
      <PageHeader title="Analytics" description="Operational activity across EthioAlert regions." />
      <div className="mb-6 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Active alerts" value={summary.activeAlerts ?? "—"} detail="Published" icon={BellRing} tone="red" />
        <StatCard label="Pending reports" value={summary.pendingReports ?? "—"} detail="Queue" icon={FileWarning} tone="amber" />
        <StatCard label="Open SOS" value={summary.openSos ?? "—"} detail="Active" icon={Siren} tone="orange" />
        <StatCard label="Users" value={summary.users ?? "—"} detail="Registered" icon={Users} />
      </div>

      <div className="grid gap-6 xl:grid-cols-2">
        <section className="panel p-5">
          <h2 className="mb-4 font-bold">Alerts & users by region</h2>
          <div className="h-80 w-full">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chartRegions} margin={{ top: 8, right: 8, left: 0, bottom: 8 }}>
                <CartesianGrid strokeDasharray="3 3" stroke="#e4ecec" />
                <XAxis dataKey="name" tick={{ fontSize: 11 }} />
                <YAxis allowDecimals={false} tick={{ fontSize: 11 }} />
                <Tooltip
                  formatter={(value) => [String(value), ""]}
                  labelFormatter={(label) => String(label)}
                />
                <Legend />
                <Bar dataKey="alerts" name="Alerts" fill="#c33c32" radius={[4, 4, 0, 0]} />
                <Bar dataKey="users" name="Users" fill="#e59a23" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        </section>

        <section className="panel p-5">
          <h2 className="mb-4 font-bold">Operations mix</h2>
          <div className="h-80 w-full">
            {pieData.length === 0 ? (
              <p className="grid h-full place-items-center text-sm text-[#667b80]">No summary data yet.</p>
            ) : (
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={pieData}
                    dataKey="value"
                    nameKey="name"
                    cx="50%"
                    cy="50%"
                    outerRadius={110}
                    innerRadius={48}
                    paddingAngle={2}
                    label
                  >
                    {pieData.map((_, i) => (
                      <Cell key={i} fill={PIE_COLORS[i % PIE_COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip />
                  <Legend />
                </PieChart>
              </ResponsiveContainer>
            )}
          </div>
        </section>
      </div>
    </>
  );
}
