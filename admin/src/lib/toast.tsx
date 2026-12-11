"use client";

import { useSyncExternalStore } from "react";

// toast() from the reference HTML: one message at a time, hidden after 3.4 s.
let message: string | null = null;
let timer: ReturnType<typeof setTimeout> | undefined;
const listeners = new Set<() => void>();
const emit = () => listeners.forEach((fn) => fn());

export function toast(msg: string) {
  message = msg;
  clearTimeout(timer);
  timer = setTimeout(() => {
    message = null;
    emit();
  }, 3400);
  emit();
}

function subscribe(fn: () => void) {
  listeners.add(fn);
  return () => listeners.delete(fn);
}

export function Toaster() {
  const msg = useSyncExternalStore(subscribe, () => message, () => null);
  return <div id="toastRoot">{msg && <div className="toast" role="status">{msg}</div>}</div>;
}
