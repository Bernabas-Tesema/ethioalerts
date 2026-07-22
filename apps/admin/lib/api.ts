import { clearTokens, getTokens, setTokens, setUser } from "./auth";

export const getApiBase = () =>
  process.env.NEXT_PUBLIC_API_URL || "http://localhost:3000/api/v1";

const ADMIN_ROLES = new Set([
  "SUPER_ADMINISTRATOR",
  "REGIONAL_ADMINISTRATOR",
  "GOVERNMENT_AUTHORITY",
]);

export function isAdminUser(user: { roles?: string[] } | null | undefined) {
  return Boolean(user?.roles?.some((role) => ADMIN_ROLES.has(role)));
}

export async function refreshAccessToken() {
  const refreshToken = getTokens()?.refreshToken;
  if (!refreshToken) return false;
  const response = await fetch(`${getApiBase()}/auth/refresh`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ refreshToken }),
  });
  if (!response.ok) {
    clearTokens();
    return false;
  }
  const data = await response.json();
  setTokens({
    accessToken: data.accessToken,
    refreshToken: data.refreshToken || refreshToken,
  });
  if (data.user) setUser(data.user);
  return true;
}

export async function authFetch(path: string, init: RequestInit = {}, retried = false): Promise<Response> {
  const token = getTokens()?.accessToken;
  const response = await fetch(`${getApiBase()}${path}`, {
    ...init,
    headers: {
      "Content-Type": "application/json",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...init.headers,
    },
  });

  if (response.status === 401 && !retried) {
    const refreshed = await refreshAccessToken();
    if (refreshed) return authFetch(path, init, true);
    clearTokens();
    if (typeof window !== "undefined") window.location.href = "/login";
  }
  return response;
}

export async function fetchJson<T>(path: string): Promise<T | null> {
  try {
    const response = await authFetch(path);
    if (!response.ok) return null;
    return response.json();
  } catch {
    return null;
  }
}

export async function postJson<T>(path: string, body: unknown): Promise<{ ok: boolean; data?: T; message?: string }> {
  try {
    const response = await authFetch(path, { method: "POST", body: JSON.stringify(body) });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      return {
        ok: false,
        message: typeof data.message === "string" ? data.message : Array.isArray(data.message) ? data.message.join(", ") : "Request failed",
      };
    }
    return { ok: true, data: data as T };
  } catch {
    return { ok: false, message: "Network error" };
  }
}

export async function patchJson<T>(path: string, body?: unknown): Promise<{ ok: boolean; data?: T; message?: string }> {
  try {
    const response = await authFetch(path, {
      method: "PATCH",
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) {
      return {
        ok: false,
        message: typeof data.message === "string" ? data.message : Array.isArray(data.message) ? data.message.join(", ") : "Request failed",
      };
    }
    return { ok: true, data: data as T };
  } catch {
    return { ok: false, message: "Network error" };
  }
}
