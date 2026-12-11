"use client";

import { useCallback, useEffect, useState, useSyncExternalStore } from "react";
import { api, fetchAll } from "./api";
import { toast } from "./toast";

// Every successful change bumps this, so all loaded lists, the counts and the sidebar badge reload.
let version = 0;
const listeners = new Set<() => void>();
export function invalidate() {
  version++;
  listeners.forEach((fn) => fn());
}
function subscribe(fn: () => void) {
  listeners.add(fn);
  return () => listeners.delete(fn);
}
const useVersion = () => useSyncExternalStore(subscribe, () => version, () => 0);

type State<T> = { key: string | null; data?: T; error?: string };

// key === null: do not load. Old data stays on screen while the same key reloads.
export function useLoad<T>(key: string | null, load: () => Promise<T>) {
  const v = useVersion();
  const [state, setState] = useState<State<T>>({ key: null });
  const [tick, setTick] = useState(0);

  useEffect(() => {
    if (key === null) return;
    let stale = false;
    load()
      .then((data) => !stale && setState({ key, data }))
      .catch((e: Error) => !stale && setState({ key, error: e.message }));
    return () => {
      stale = true;
    };
    // load is rebuilt every render; key says when it changes
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [key, tick, v]);

  const current = state.key === key ? state : undefined;
  return {
    data: current?.data,
    error: current?.error,
    loading: key !== null && !current,
    reload: useCallback(() => setTick((t) => t + 1), []),
  };
}

export const useFetch = <T>(path: string | null) => useLoad<T>(path, () => api<T>(path!));
// All pages of an admin list
export const useFetchAll = <T>(path: string | null) => useLoad<T[]>(path && `all:${path}`, () => fetchAll<T>(path!));

export const errorText = (e: unknown) => (e instanceof Error ? e.message : "Алдаа гарлаа. Дахин оролдоно уу.");

// Runs a change, reloads the data and shows the toast. Returns true on success.
export async function run(action: () => Promise<unknown>, success?: string): Promise<boolean> {
  try {
    await action();
    invalidate();
    if (success) toast(success);
    return true;
  } catch (e) {
    toast(errorText(e));
    return false;
  }
}
