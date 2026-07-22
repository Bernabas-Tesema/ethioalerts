export type AuthTokens = { accessToken: string; refreshToken?: string };
const TOKENS = "ethioalert_tokens";
const USER = "ethioalert_user";

export function getTokens(): AuthTokens | null {
  if (typeof window === "undefined") return null;
  try { return JSON.parse(localStorage.getItem(TOKENS) || "null"); } catch { return null; }
}
export function setTokens(tokens: AuthTokens) { localStorage.setItem(TOKENS, JSON.stringify(tokens)); }
export function clearTokens() { localStorage.removeItem(TOKENS); localStorage.removeItem(USER); }
export function getUser<T = Record<string, unknown>>(): T | null {
  if (typeof window === "undefined") return null;
  try { return JSON.parse(localStorage.getItem(USER) || "null"); } catch { return null; }
}
export function setUser(user: unknown) { localStorage.setItem(USER, JSON.stringify(user)); }
