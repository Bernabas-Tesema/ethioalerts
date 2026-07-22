"use client";

import Link from "next/link";
import { Suspense, useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { Plus } from "lucide-react";
import PageHeader from "@/components/PageHeader";
import DataTable from "@/components/DataTable";
import StatusBadge from "@/components/StatusBadge";
import { authFetch, fetchJson, patchJson } from "@/lib/api";

type Alert = {
  id: string;
  title: string;
  body?: string;
  severity: string;
  status: string;
  category?: string;
  region?: string;
  zone?: string;
  woreda?: string;
  kebele?: string;
  isNational?: boolean;
  targetType?: string;
  createdAt?: string;
};

function AlertsPageInner() {
  const searchParams = useSearchParams();
  const [alerts, setAlerts] = useState<Alert[]>([]);
  const [notes, setNotes] = useState("Reviewed and approved for public release.");
  const [message, setMessage] = useState("");
  const [busyId, setBusyId] = useState<string | null>(null);

  const load = () =>
    fetchJson<Alert[]>("/admin/alerts?page=1&limit=50").then((data) =>
      setAlerts(Array.isArray(data) ? data : []),
    );

  useEffect(() => {
    load();
  }, []);

  useEffect(() => {
    if (searchParams.get("saved") === "1") {
      setMessage("Draft saved. Submit it for verification when ready.");
    }
  }, [searchParams]);

  function placeLabel(r: Alert) {
    if (r.isNational) return "National";
    return [r.kebele, r.woreda, r.zone, r.region].filter(Boolean).join(", ") || "—";
  }

  async function runAction(id: string, action: () => Promise<string>) {
    setBusyId(id);
    try {
      setMessage(await action());
      await load();
    } finally {
      setBusyId(null);
    }
  }

  const submit = (id: string) =>
    runAction(id, async () => {
      const res = await authFetch(`/alerts/${id}/submit`, { method: "POST" });
      if (res.ok) return "Alert submitted for verification.";
      const data = await res.json().catch(() => ({}));
      return formatError(data, "Submit failed. Only the creator can submit a draft.");
    });

  const verify = (id: string) =>
    runAction(id, async () => {
      const result = await patchJson(`/verification/alerts/${id}/verify`, {
        notes: notes.trim() || "Verified by operations.",
      });
      return result.ok
        ? "Alert verified. It can now be published."
        : result.message || "Verify failed. Alert must be pending verification.";
    });

  const publish = (id: string) =>
    runAction(id, async () => {
      const res = await authFetch(`/alerts/${id}/publish`, { method: "POST" });
      if (res.ok) {
        return "Alert published. Matching residents (National ID + place) get message & voice warning.";
      }
      const data = await res.json().catch(() => ({}));
      return formatError(data, "Publish failed. Verify the alert first.");
    });

  return (
    <>
      <PageHeader
        title="Alerts"
        description="Draft → Submit → Verify → Publish. Residents matching the target place receive message and voice alerts."
        action={
          <Link href="/dashboard/alerts/new" className="btn btn-primary inline-flex items-center gap-2">
            <Plus size={16} /> Add new alert
          </Link>
        }
      />
      {message && (
        <p className="mb-3 rounded-md bg-[#e1f1f0] px-3 py-2 text-sm text-[#0d6b6d]">{message}</p>
      )}
      <label className="mb-4 block max-w-xl text-xs font-semibold text-[#667b80]">
        Verification notes (used when you click Verify)
        <input className="input mt-1" value={notes} onChange={(e) => setNotes(e.target.value)} />
      </label>
      <DataTable
        rows={alerts}
        empty="No alerts yet. Click Add new alert to create a draft."
        columns={[
          { key: "title", label: "Alert" },
          { key: "severity", label: "Severity", render: (r) => <StatusBadge status={r.severity} /> },
          { key: "place", label: "Target place", render: (r) => placeLabel(r) },
          { key: "status", label: "Status", render: (r) => <StatusBadge status={r.status} /> },
          {
            key: "id",
            label: "Actions",
            render: (r) => {
              const busy = busyId === r.id;
              return (
                <div className="flex flex-wrap gap-2">
                  {r.status === "DRAFT" && (
                    <button
                      disabled={busy}
                      onClick={() => submit(r.id)}
                      className="text-xs font-semibold text-[#0d6b6d] disabled:opacity-50"
                    >
                      Submit
                    </button>
                  )}
                  {r.status === "PENDING_VERIFICATION" && (
                    <button
                      disabled={busy}
                      onClick={() => verify(r.id)}
                      className="text-xs font-semibold text-[#27825b] disabled:opacity-50"
                    >
                      Verify
                    </button>
                  )}
                  {r.status === "VERIFIED" && (
                    <button
                      disabled={busy}
                      onClick={() => publish(r.id)}
                      className="text-xs font-semibold text-[#c33c32] disabled:opacity-50"
                    >
                      Publish
                    </button>
                  )}
                  {r.status === "PUBLISHED" && (
                    <span className="text-xs text-[#667b80]">Live</span>
                  )}
                </div>
              );
            },
          },
        ]}
      />
    </>
  );
}

function formatError(data: { message?: string | string[] }, fallback: string) {
  if (typeof data.message === "string") return data.message;
  if (Array.isArray(data.message)) return data.message.join(", ");
  return fallback;
}

export default function AlertsPage() {
  return (
    <Suspense fallback={<p className="text-sm text-[#667b80]">Loading alerts…</p>}>
      <AlertsPageInner />
    </Suspense>
  );
}
