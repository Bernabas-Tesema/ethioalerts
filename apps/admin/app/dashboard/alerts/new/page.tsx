"use client";

import Link from "next/link";
import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import PageHeader from "@/components/PageHeader";
import { postJson } from "@/lib/api";

const ETHIOPIAN_REGIONS = [
  "Addis Ababa",
  "Afar",
  "Amhara",
  "Benishangul-Gumuz",
  "Central Ethiopia",
  "Dire Dawa",
  "Gambela",
  "Harari",
  "Oromia",
  "Sidama",
  "Somali",
  "South Ethiopia",
  "South West Ethiopia",
  "Tigray",
];

export default function NewAlertPage() {
  const router = useRouter();
  const [title, setTitle] = useState("");
  const [body, setBody] = useState("");
  const [severity, setSeverity] = useState("HIGH");
  const [category, setCategory] = useState("PUBLIC_SAFETY_WARNING");
  const [scope, setScope] = useState<"PLACE" | "NATIONAL">("PLACE");
  const [region, setRegion] = useState("Addis Ababa");
  const [zone, setZone] = useState("");
  const [woreda, setWoreda] = useState("");
  const [kebele, setKebele] = useState("");
  const [place, setPlace] = useState("");
  const [centerLat, setCenterLat] = useState("");
  const [centerLng, setCenterLng] = useState("");
  const [radiusKm, setRadiusKm] = useState("");
  const [message, setMessage] = useState("");
  const [saving, setSaving] = useState(false);

  async function create(e: FormEvent) {
    e.preventDefault();
    setMessage("");

    if (scope === "PLACE" && !region.trim()) {
      setMessage("Select the region so residents there can be notified.");
      return;
    }

    const hasRadius = Boolean(centerLat && centerLng && radiusKm);
    if ((centerLat || centerLng || radiusKm) && !hasRadius) {
      setMessage("For GPS radius, fill latitude, longitude, and radius (km) together — or leave all blank.");
      return;
    }

    const specificPlace = place.trim() || kebele.trim();
    setSaving(true);
    const result = await postJson("/alerts", {
      title: title.trim(),
      body:
        scope === "PLACE" && specificPlace
          ? `${body.trim()}\n\nAffected place: ${specificPlace}${woreda ? `, ${woreda}` : ""}${zone ? `, ${zone}` : ""}, ${region}.`
          : body.trim(),
      category,
      severity,
      targetType:
        scope === "NATIONAL"
          ? "NATIONAL"
          : hasRadius
            ? "RADIUS"
            : kebele.trim() || place.trim()
              ? "KEBELE"
              : woreda.trim()
                ? "WOREDA"
                : zone.trim()
                  ? "ZONAL"
                  : "REGIONAL",
      isNational: scope === "NATIONAL",
      region: scope === "PLACE" ? region.trim() : undefined,
      zone: scope === "PLACE" ? zone.trim() || undefined : undefined,
      woreda: scope === "PLACE" ? woreda.trim() || undefined : undefined,
      kebele: scope === "PLACE" ? kebele.trim() || place.trim() || undefined : undefined,
      centerLat: hasRadius ? Number(centerLat) : undefined,
      centerLng: hasRadius ? Number(centerLng) : undefined,
      radiusKm: hasRadius ? Number(radiusKm) : undefined,
    });
    setSaving(false);

    if (!result.ok) {
      setMessage(result.message || "Unable to save draft.");
      return;
    }

    router.push("/dashboard/alerts?saved=1");
  }

  return (
    <>
      <PageHeader
        title="Add new alert"
        description="Save a draft first. Then submit → verify → publish so matching residents get the warning."
        action={
          <Link href="/dashboard/alerts" className="btn btn-secondary">
            Back to alerts
          </Link>
        }
      />
      {message && (
        <p className="mb-3 rounded-md bg-[#fde8e6] px-3 py-2 text-sm text-[#8f2a22]">{message}</p>
      )}
      <form onSubmit={create} className="panel mx-auto max-w-2xl space-y-4 p-6">
        <input
          className="input"
          placeholder="Alert title"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          required
        />
        <select className="input" value={category} onChange={(e) => setCategory(e.target.value)}>
          <option value="PUBLIC_SAFETY_WARNING">Public safety</option>
          <option value="FLOOD">Flood</option>
          <option value="FIRE">Fire</option>
          <option value="DISEASE_OUTBREAK">Disease outbreak</option>
          <option value="WEATHER_ALERT">Weather</option>
          <option value="CURFEW">Curfew</option>
          <option value="OTHER">Other</option>
        </select>
        <select className="input" value={severity} onChange={(e) => setSeverity(e.target.value)}>
          <option value="INFORMATION">Information</option>
          <option value="LOW">Low</option>
          <option value="MEDIUM">Medium</option>
          <option value="HIGH">High</option>
          <option value="CRITICAL">Critical</option>
        </select>
        <textarea
          className="input min-h-28"
          placeholder="Warning / alert message (spoken to residents)"
          value={body}
          onChange={(e) => setBody(e.target.value)}
          required
        />

        <div className="space-y-3 rounded-md border border-[#d7e1e2] bg-[#f7fbfb] p-4">
          <p className="text-xs font-bold uppercase tracking-wide text-[#0d6b6d]">Target audience</p>
          <select
            className="input"
            value={scope}
            onChange={(e) => setScope(e.target.value as "PLACE" | "NATIONAL")}
          >
            <option value="PLACE">Specific place (National ID residents)</option>
            <option value="NATIONAL">Whole country</option>
          </select>
          {scope === "PLACE" && (
            <>
              <select className="input" value={region} onChange={(e) => setRegion(e.target.value)} required>
                {ETHIOPIAN_REGIONS.map((r) => (
                  <option key={r} value={r}>
                    {r}
                  </option>
                ))}
              </select>
              <input className="input" placeholder="Zone (optional)" value={zone} onChange={(e) => setZone(e.target.value)} />
              <input className="input" placeholder="Woreda (optional)" value={woreda} onChange={(e) => setWoreda(e.target.value)} />
              <input className="input" placeholder="Kebele (optional)" value={kebele} onChange={(e) => setKebele(e.target.value)} />
              <input
                className="input"
                placeholder="Specific place / landmark (optional)"
                value={place}
                onChange={(e) => setPlace(e.target.value)}
              />
              <p className="text-xs text-[#667b80]">Optional GPS radius in kilometers around a point:</p>
              <div className="grid grid-cols-3 gap-2">
                <input className="input" placeholder="Lat" value={centerLat} onChange={(e) => setCenterLat(e.target.value)} />
                <input className="input" placeholder="Lng" value={centerLng} onChange={(e) => setCenterLng(e.target.value)} />
                <input className="input" placeholder="Radius km" value={radiusKm} onChange={(e) => setRadiusKm(e.target.value)} />
              </div>
            </>
          )}
        </div>

        <div className="flex flex-wrap gap-3">
          <button type="submit" className="btn btn-primary" disabled={saving}>
            {saving ? "Saving…" : "Save draft"}
          </button>
          <Link href="/dashboard/alerts" className="btn btn-secondary">
            Cancel
          </Link>
        </div>
      </form>
    </>
  );
}
