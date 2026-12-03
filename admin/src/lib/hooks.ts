"use client";

import { useCallback, useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { toast } from "sonner";
import { api } from "./api";

type State<T> = { path: string | null; data?: T; error?: string };

// path === null: do not load. Old data is shown while reloading the same path.
export function useFetch<T>(path: string | null) {
  const [state, setState] = useState<State<T>>({ path: null });
  const [tick, setTick] = useState(0);

  useEffect(() => {
    if (path === null) return;
    let stale = false;
    api<T>(path)
      .then((data) => !stale && setState({ path, data }))
      .catch((e: Error) => !stale && setState({ path, error: e.message }));
    return () => {
      stale = true;
    };
  }, [path, tick]);

  const current = state.path === path ? state : undefined;
  return {
    data: current?.data,
    error: current?.error,
    loading: path !== null && !current,
    reload: useCallback(() => setTick((t) => t + 1), []),
  };
}

// Runs an action and shows a toast. Returns true on success.
export async function run(action: () => Promise<unknown>, success: string): Promise<boolean> {
  try {
    await action();
    toast.success(success);
    return true;
  } catch (e) {
    toast.error(e instanceof Error ? e.message : "Алдаа гарлаа.");
    return false;
  }
}

// Filters and page number live in the URL, so Back and refresh keep them.
export function useQuery() {
  const params = useSearchParams();
  const router = useRouter();
  const pathname = usePathname();
  const get = (key: string, fallback = "") => params.get(key) ?? fallback;
  const set = (values: Record<string, string>) => {
    const next = new URLSearchParams(window.location.search);
    if (!("page" in values)) next.delete("page");
    for (const [k, v] of Object.entries(values)) {
      if (v) next.set(k, v);
      else next.delete(k);
    }
    const s = next.toString();
    router.replace(s ? `${pathname}?${s}` : pathname, { scroll: false });
  };
  return { get, set };
}
