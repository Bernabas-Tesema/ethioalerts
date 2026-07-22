"use client";

import { FormEvent, useState } from "react";
import { useRouter } from "next/navigation";
import { LockKeyhole } from "lucide-react";
import { getApiBase, isAdminUser } from "@/lib/api";
import { setTokens, setUser } from "@/lib/auth";

export default function LoginPage() {
  const [email, setEmail] = useState("admin@ethioalert.gov.et");
  const [password, setPassword] = useState("Admin@EthioAlert1!");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  async function login(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    setError("");
    try {
      const response = await fetch(`${getApiBase()}/auth/login`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ destination: email, password }),
      });
      const data = await response.json().catch(() => ({}));
      if (!response.ok) throw new Error(data.message || "Unable to sign in.");
      if (!isAdminUser(data.user)) {
        throw new Error("This account is not authorized for the operations console.");
      }
      setTokens({
        accessToken: data.accessToken || data.token,
        refreshToken: data.refreshToken,
      });
      if (data.user) setUser(data.user);
      router.push("/dashboard");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Unable to sign in.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="grid min-h-screen place-items-center bg-[#073d43] p-5">
      <section className="w-full max-w-md rounded-xl bg-white p-7 shadow-2xl">
        <div className="mb-8 flex items-center gap-3">
          <img src="/icons/alerts.png" alt="" className="h-12 w-12 object-contain" />
          <div>
            <h1 className="text-xl font-bold">EthioAlert</h1>
            <p className="text-sm text-[#667b80]">Operations Console</p>
          </div>
        </div>
        <form onSubmit={login} className="space-y-4">
          <label className="block text-sm font-semibold">
            Email
            <input
              className="input mt-1.5"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
              autoComplete="email"
            />
          </label>
          <label className="block text-sm font-semibold">
            Password
            <input
              className="input mt-1.5"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
              autoComplete="current-password"
            />
          </label>
          {error && <p className="rounded-md bg-red-50 p-3 text-sm text-red-800">{error}</p>}
          <button disabled={loading} className="btn btn-primary w-full gap-2 disabled:opacity-60">
            <LockKeyhole size={16} />
            {loading ? "Signing in…" : "Sign in securely"}
          </button>
        </form>
        <p className="mt-6 border-t pt-4 text-xs text-[#667b80]">
          Demo admin: admin@ethioalert.gov.et / Admin@EthioAlert1!
        </p>
      </section>
    </main>
  );
}
