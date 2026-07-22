"use client";

import { useEffect, useState } from "react";
import DataTable from "@/components/DataTable";
import PageHeader from "@/components/PageHeader";
import StatusBadge from "@/components/StatusBadge";
import { authFetch, fetchJson } from "@/lib/api";

type SOS = {
  id: string;
  lat: number;
  lng: number;
  status: string;
  message?: string;
  createdAt?: string;
  user?: { fullName?: string; phone?: string; region?: string };
};

export default function SosPage() {
  const [rows, setRows] = useState<SOS[]>([]);
  const [message, setMessage] = useState("");
  const load = () =>
    fetchJson<SOS[]>("/admin/sos").then((data) => setRows(Array.isArray(data) ? data : []));

  useEffect(() => {
    load();
    const timer = setInterval(load, 20000);
    return () => clearInterval(timer);
  }, []);

  const resolve = async (id: string) => {
    const res = await authFetch(`/admin/sos/${id}/resolve`, { method: "PATCH" });
    setMessage(res.ok ? "SOS resolved." : "Unable to resolve SOS.");
    load();
  };

  return (
    <>
      <PageHeader
        title="Active SOS events"
        description="Urgent assistance requests requiring coordinated response. Auto-refreshes every 20 seconds."
      />
      {message && <p className="mb-3 rounded-md bg-[#e1f1f0] px-3 py-2 text-sm text-[#0d6b6d]">{message}</p>}
      <DataTable
        rows={rows}
        empty="No open SOS events."
        columns={[
          { key: "user", label: "Requester", render: (r) => r.user?.fullName || "Unidentified" },
          {
            key: "phone",
            label: "Phone",
            render: (r) => r.user?.phone || "—",
          },
          {
            key: "location",
            label: "Location",
            render: (r) =>
              `${r.lat.toFixed(4)}, ${r.lng.toFixed(4)}${r.user?.region ? ` · ${r.user.region}` : ""}`,
          },
          { key: "message", label: "Details", render: (r) => r.message || "—" },
          { key: "status", label: "Status", render: (r) => <StatusBadge status={r.status} /> },
          {
            key: "id",
            label: "Action",
            render: (r) => (
              <button onClick={() => resolve(r.id)} className="text-xs font-bold text-[#0d6b6d]">
                Resolve
              </button>
            ),
          },
        ]}
      />
    </>
  );
}
