"use client";

import { useEffect, useState } from "react";
import DataTable from "@/components/DataTable";
import PageHeader from "@/components/PageHeader";
import StatusBadge from "@/components/StatusBadge";
import { authFetch, fetchJson } from "@/lib/api";

type Report = {
  id: string;
  category?: string;
  description?: string;
  status: string;
  createdAt?: string;
  anonymous?: boolean;
  lat?: number;
  lng?: number;
  media?: { url?: string }[];
};

export default function ReportsPage() {
  const [rows, setRows] = useState<Report[]>([]);
  const [message, setMessage] = useState("");
  const load = () =>
    fetchJson<Report[]>("/admin/moderation-queue").then((data) =>
      setRows(Array.isArray(data) ? data : []),
    );

  useEffect(() => {
    load();
  }, []);

  const moderate = async (id: string, action: "verified" | "rejected" | "escalated") => {
    const res = await authFetch(`/reports/${id}/${action}`, { method: "PATCH" });
    setMessage(res.ok ? `Report ${action}.` : "Moderation action failed.");
    load();
  };

  return (
    <>
      <PageHeader
        title="Moderation queue"
        description="Assess community reports before action or escalation."
      />
      {message && <p className="mb-3 rounded-md bg-[#e1f1f0] px-3 py-2 text-sm text-[#0d6b6d]">{message}</p>}
      <DataTable
        rows={rows}
        empty="The moderation queue is clear."
        columns={[
          { key: "category", label: "Category" },
          { key: "description", label: "Report" },
          {
            key: "location",
            label: "Location",
            render: (r) =>
              r.lat != null && r.lng != null ? `${r.lat.toFixed(4)}, ${r.lng.toFixed(4)}` : "—",
          },
          {
            key: "media",
            label: "Media",
            render: (r) =>
              r.media?.length ? (
                <a className="text-xs font-semibold text-[#0d6b6d]" href={r.media[0].url} target="_blank" rel="noreferrer">
                  View
                </a>
              ) : (
                "—"
              ),
          },
          {
            key: "anonymous",
            label: "Reporter",
            render: (r) => (r.anonymous ? "Anonymous" : "Registered user"),
          },
          { key: "status", label: "Status", render: (r) => <StatusBadge status={r.status} /> },
          {
            key: "id",
            label: "Decision",
            render: (r) => (
              <div className="flex flex-wrap gap-3">
                <button onClick={() => moderate(r.id, "verified")} className="text-xs font-bold text-[#27825b]">
                  Accept
                </button>
                <button onClick={() => moderate(r.id, "escalated")} className="text-xs font-bold text-[#e59a23]">
                  Escalate
                </button>
                <button onClick={() => moderate(r.id, "rejected")} className="text-xs font-bold text-[#c33c32]">
                  Dismiss
                </button>
              </div>
            ),
          },
        ]}
      />
    </>
  );
}
