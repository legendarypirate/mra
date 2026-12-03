import { clearToken, getToken } from "./auth";
import type { Page } from "./types";

export const API_URL = (process.env.NEXT_PUBLIC_API_URL || "http://localhost:4100").replace(/\/$/, "");

export class ApiError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

type Options = { method?: "GET" | "POST" | "PUT" | "DELETE"; body?: unknown };

async function request(path: string, { method = "GET", body }: Options = {}): Promise<Response> {
  const token = getToken();
  const headers: Record<string, string> = {};
  if (token) headers.Authorization = `Bearer ${token}`;
  const isForm = body instanceof FormData;
  if (body !== undefined && !isForm) headers["Content-Type"] = "application/json";

  let res: Response;
  try {
    res = await fetch(`${API_URL}/api/admin${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : isForm ? body : JSON.stringify(body),
    });
  } catch {
    throw new ApiError(0, "Сервертэй холбогдож чадсангүй. Интернэт холболтоо шалгана уу.");
  }

  if (!res.ok) {
    const data = await res.json().catch(() => null);
    // Token expired or admin switched off: the shell then sends the user to /login.
    // Only clear the token this request used, not one from a newer login.
    if (res.status === 401 && path !== "/auth/login" && token && getToken() === token) clearToken();
    throw new ApiError(res.status, data?.message || "Алдаа гарлаа. Дахин оролдоно уу.");
  }
  return res;
}

export async function api<T = unknown>(path: string, options?: Options): Promise<T> {
  return (await request(path, options)).json();
}

export async function fetchAll<T>(path: string): Promise<T[]> {
  const items: T[] = [];
  for (let page = 1; ; page++) {
    const data = await api<Page<T>>(`${path}${path.includes("?") ? "&" : "?"}limit=100&page=${page}`);
    items.push(...data.items);
    if (page >= data.pages) return items;
  }
}

export async function download(path: string, filename: string) {
  const url = URL.createObjectURL(await (await request(path)).blob());
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
}

export const imageUrl = (path: string) => (path ? `${API_URL}${path}` : "");

export const toQuery = (params: Record<string, string | number | undefined | null>) => {
  const q = new URLSearchParams();
  for (const [k, v] of Object.entries(params)) if (v !== undefined && v !== null && v !== "") q.set(k, String(v));
  const s = q.toString();
  return s ? `?${s}` : "";
};
