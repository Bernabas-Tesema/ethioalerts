"use client";

import { FormEvent, useEffect, useState } from "react";
import DataTable from "@/components/DataTable";
import PageHeader from "@/components/PageHeader";
import StatusBadge from "@/components/StatusBadge";
import { fetchJson, postJson } from "@/lib/api";

type Resource = {
  id: string;
  name: string;
  type?: string;
  region?: string;
  isActive?: boolean;
  phone?: string;
  lat?: number;
  lng?: number;
};

export default function ResourcesPage() {
  const [rows, setRows] = useState<Resource[]>([]);
  const [message, setMessage] = useState("");
  const [form, setForm] = useState({
    name: "",
    type: "HOSPITAL",
    region: "Addis Ababa",
    phone: "",
    lat: "9.03",
    lng: "38.74",
  });

  const load = () =>
    fetchJson<Resource[]>("/resources").then((data) => setRows(Array.isArray(data) ? data : []));

  useEffect(() => {
    load();
  }, []);

  async function create(e: FormEvent) {
    e.preventDefault();
    const result = await postJson("/resources", {
      name: form.name,
      type: form.type,
      region: form.region,
      phone: form.phone || undefined,
      lat: Number(form.lat),
      lng: Number(form.lng),
      isActive: true,
    });
    setMessage(result.ok ? "Resource created." : result.message || "Create failed.");
    if (result.ok) {
      setForm((f) => ({ ...f, name: "", phone: "" }));
      load();
    }
  }

  return (
    <>
      <PageHeader
        title="Emergency resources"
        description="Hospitals, shelters, responders, and essential services."
      />
      {message && <p className="mb-3 rounded-md bg-[#e1f1f0] px-3 py-2 text-sm text-[#0d6b6d]">{message}</p>}
      <div className="grid gap-6 xl:grid-cols-[1fr_320px]">
        <DataTable
          rows={rows}
          empty="No emergency resources found."
          columns={[
            { key: "name", label: "Resource" },
            { key: "type", label: "Type" },
            { key: "region", label: "Region" },
            { key: "phone", label: "Contact", render: (r) => r.phone || "—" },
            {
              key: "isActive",
              label: "Availability",
              render: (r) => <StatusBadge status={r.isActive === false ? "inactive" : "active"} />,
            },
          ]}
        />
        <form onSubmit={create} className="panel h-fit space-y-3 p-5">
          <h2 className="font-bold">Add resource</h2>
          <input
            className="input"
            placeholder="Name"
            value={form.name}
            onChange={(e) => setForm({ ...form, name: e.target.value })}
            required
          />
          <select className="input" value={form.type} onChange={(e) => setForm({ ...form, type: e.target.value })}>
            <option value="HOSPITAL">Hospital</option>
            <option value="CLINIC">Clinic</option>
            <option value="POLICE">Police</option>
            <option value="FIRE_STATION">Fire station</option>
            <option value="SHELTER">Shelter</option>
            <option value="BLOOD_CENTER">Blood center</option>
            <option value="WATER_POINT">Water point</option>
            <option value="PHARMACY">Pharmacy</option>
            <option value="SAFE_ZONE">Safe zone</option>
          </select>
          <input
            className="input"
            placeholder="Region"
            value={form.region}
            onChange={(e) => setForm({ ...form, region: e.target.value })}
            required
          />
          <input
            className="input"
            placeholder="Phone"
            value={form.phone}
            onChange={(e) => setForm({ ...form, phone: e.target.value })}
          />
          <div className="grid grid-cols-2 gap-2">
            <input
              className="input"
              placeholder="Lat"
              value={form.lat}
              onChange={(e) => setForm({ ...form, lat: e.target.value })}
              required
            />
            <input
              className="input"
              placeholder="Lng"
              value={form.lng}
              onChange={(e) => setForm({ ...form, lng: e.target.value })}
              required
            />
          </div>
          <button className="btn btn-primary w-full">Create resource</button>
        </form>
      </div>
    </>
  );
}
