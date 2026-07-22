"use client";

import { useEffect, useState } from "react";
import DataTable from "@/components/DataTable";
import PageHeader from "@/components/PageHeader";
import StatusBadge from "@/components/StatusBadge";
import { fetchJson, patchJson } from "@/lib/api";
import { getUser } from "@/lib/auth";

type User = {
  id: string;
  fullName?: string;
  email?: string;
  phone?: string;
  roles?: string[];
  accountStatus?: string;
  region?: string;
  createdAt?: string;
};

const ROLE_OPTIONS = [
  "CITIZEN",
  "VERIFIED_REPORTER",
  "EMERGENCY_RESPONDER",
  "HOSPITAL",
  "NGO",
  "GOVERNMENT_AUTHORITY",
  "REGIONAL_ADMINISTRATOR",
  "SUPER_ADMINISTRATOR",
];

export default function UsersPage() {
  const [rows, setRows] = useState<User[]>([]);
  const [page, setPage] = useState(1);
  const [message, setMessage] = useState("");
  const isSuper = getUser<{ roles?: string[] }>()?.roles?.includes("SUPER_ADMINISTRATOR");

  const load = () =>
    fetchJson<User[]>(`/admin/users?page=${page}&limit=20`).then((data) =>
      setRows(Array.isArray(data) ? data : []),
    );

  useEffect(() => {
    load();
  }, [page]);

  async function updateUser(id: string, payload: { accountStatus?: string; roles?: string[] }) {
    const result = await patchJson(`/admin/users/${id}`, payload);
    setMessage(result.ok ? "User updated." : result.message || "Update failed.");
    if (result.ok) load();
  }

  return (
    <>
      <PageHeader title="Users" description="Platform accounts and operational access roles." />
      {message && <p className="mb-3 rounded-md bg-[#e1f1f0] px-3 py-2 text-sm text-[#0d6b6d]">{message}</p>}
      <DataTable
        rows={rows}
        empty="No users could be loaded."
        columns={[
          { key: "fullName", label: "Name", render: (r) => r.fullName || "—" },
          { key: "email", label: "Contact", render: (r) => r.email || r.phone || "—" },
          {
            key: "roles",
            label: "Roles",
            render: (r) =>
              isSuper ? (
                <select
                  className="input max-w-[180px]"
                  value={(r.roles || ["CITIZEN"])[0]}
                  onChange={(e) => updateUser(r.id, { roles: [e.target.value] })}
                >
                  {ROLE_OPTIONS.map((role) => (
                    <option key={role} value={role}>
                      {role}
                    </option>
                  ))}
                </select>
              ) : (
                <span className="rounded bg-[#e1f1f0] px-2 py-1 text-xs font-bold uppercase text-[#0d6b6d]">
                  {(r.roles || []).join(", ") || "CITIZEN"}
                </span>
              ),
          },
          {
            key: "accountStatus",
            label: "Status",
            render: (r) => <StatusBadge status={r.accountStatus || "ACTIVE"} />,
          },
          { key: "region", label: "Region" },
          {
            key: "id",
            label: "Actions",
            render: (r) =>
              isSuper ? (
                <div className="flex gap-2">
                  <button
                    className="text-xs font-bold text-[#27825b]"
                    onClick={() => updateUser(r.id, { accountStatus: "ACTIVE" })}
                  >
                    Activate
                  </button>
                  <button
                    className="text-xs font-bold text-[#c33c32]"
                    onClick={() => updateUser(r.id, { accountStatus: "SUSPENDED" })}
                  >
                    Suspend
                  </button>
                </div>
              ) : (
                "—"
              ),
          },
        ]}
      />
      <div className="mt-4 flex gap-2">
        <button className="btn btn-secondary" disabled={page <= 1} onClick={() => setPage((p) => p - 1)}>
          Previous
        </button>
        <button className="btn btn-secondary" onClick={() => setPage((p) => p + 1)}>
          Next
        </button>
      </div>
    </>
  );
}
