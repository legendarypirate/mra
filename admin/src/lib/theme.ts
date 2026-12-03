"use client";

import { useEffect } from "react";
import { useLocal, writeLocal } from "./storage";

const KEY = "mra-admin-theme";
export type Theme = "light" | "dark";

// Runs before first paint (see app/layout.tsx) so dark mode does not flash.
export const themeScript = `try{if(localStorage.getItem("${KEY}")==="dark")document.documentElement.classList.add("dark")}catch(e){}`;

export function useTheme(): [Theme, () => void] {
  const theme: Theme = useLocal(KEY) === "dark" ? "dark" : "light";
  useEffect(() => {
    document.documentElement.classList.toggle("dark", theme === "dark");
  }, [theme]);
  return [theme, () => writeLocal(KEY, theme === "dark" ? "light" : "dark")];
}
