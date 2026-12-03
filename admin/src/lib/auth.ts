"use client";

import { createContext, useContext } from "react";
import { readLocal, useLocal, writeLocal } from "./storage";
import type { Admin } from "./types";

const KEY = "mra-admin-token";

export const getToken = () => readLocal(KEY);
export const setToken = (token: string) => writeLocal(KEY, token);
export const clearToken = () => writeLocal(KEY, null);
export const useToken = () => useLocal(KEY);

export const AdminContext = createContext<Admin | null>(null);
export function useAdmin(): Admin {
  const admin = useContext(AdminContext);
  if (!admin) throw new Error("AdminContext missing");
  return admin;
}
