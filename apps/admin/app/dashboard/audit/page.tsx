"use client";

import { useEffect, useState } from "react";
import DataTable from "@/components/DataTable";
import PageHeader from "@/components/PageHeader";
import { fetchJson } from "@/lib/api";

type Audit = {
  id: string;
  actorId?: string;
  action: string;
  resource?: string;
  resourceId?: string;
  createdAt?: string;
};

export default function AuditPage() {
  const [rows, setRows] = useState<Audit[]>([]);

  useEffect(() => {
    fetchJson<Audit[]>("/admin/audit-logs").then((data) =>
      setRows(Array.isArray(data) ? data : []),
    );
  }, []);

  return (
    <>
      <PageHeader
        title="Audit log"
        description="Trace sensitive actions across the operations console."
      />
      <DataTable
        rows={rows}
        empty="No audit records available."
        columns={[
          { key: "createdAt", label: "Time" },
          { key: "actorId", label: "Actor", render: (r) => r.actorId || "System" },
          { key: "action", label: "Action" },
          { key: "resource", label: "Target" },
          { key: "resourceId", label: "Resource ID" },
        ]}
      />
    </>
  );
}
