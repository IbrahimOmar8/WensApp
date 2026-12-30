import type { ApiErrorBody } from './types';

/** Empty in development (Vite proxies /api). Set VITE_API_URL when the site and the API are on different hosts. */
const API_BASE = (import.meta.env.VITE_API_URL as string | undefined)?.replace(/\/$/, '') ?? '';

const TOKEN_KEY = 'wens.token';

export const tokenStore = {
  get: () => localStorage.getItem(TOKEN_KEY),
  set: (t: string) => localStorage.setItem(TOKEN_KEY, t),
  clear: () => localStorage.removeItem(TOKEN_KEY),
};

export class ApiError extends Error {
  constructor(public status: number, message: string, public fields?: Record<string, string>) {
    super(message);
  }
}

let onUnauthorized: () => void = () => {};
export function setUnauthorizedHandler(fn: () => void) { onUnauthorized = fn; }

export async function request<T>(method: string, path: string, body?: unknown): Promise<T> {
  const headers: Record<string, string> = {};
  const token = tokenStore.get();
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body !== undefined) headers['Content-Type'] = 'application/json';

  let res: Response;
  try {
    res = await fetch(`${API_BASE}/api${path}`, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  } catch {
    throw new ApiError(0, 'network');
  }
  if (res.status === 401 && token) onUnauthorized();
  if (!res.ok) {
    let data: ApiErrorBody = {};
    try { data = await res.json(); } catch { /* empty body */ }
    throw new ApiError(res.status, data.message ?? res.statusText, data.fields);
  }
  if (res.status === 204) return undefined as T;
  const text = await res.text();
  return (text ? JSON.parse(text) : undefined) as T;
}

export const get = <T,>(p: string) => request<T>('GET', p);
export const post = <T,>(p: string, b?: unknown) => request<T>('POST', p, b ?? {});
export const put = <T,>(p: string, b: unknown) => request<T>('PUT', p, b);
export const del = <T,>(p: string) => request<T>('DELETE', p);
