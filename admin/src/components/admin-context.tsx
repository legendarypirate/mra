"use client";

import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import type { Company, MraEvent, Notice, Registration, SportInfo, SportKind, SportMatch } from "@/lib/types";
import { DEFAULT_FEE_YEAR } from "@/lib/mra";
import { Modals } from "./modals";

// openModal(type, payload) from the reference HTML
export type ModalState =
  | { type: "eventForm"; event?: MraEvent }
  | { type: "companyForm"; company?: Company }
  | { type: "duesForm"; companyId: number; companyName: string; year?: number }
  | { type: "noticeForm"; notice?: Notice }
  | { type: "sportSettings"; kind: SportKind; info: SportInfo }
  | { type: "matchForm"; kind: SportKind; match?: SportMatch }
  | { type: "registrationDetail"; reg: Registration }
  | { type: "rejectForm"; reg: Registration };

type AdminState = {
  feeYear: number;
  setFeeYear: (y: number) => void;
  modal: ModalState | null;
  openModal: (m: ModalState) => void;
  closeModal: () => void;
};

const Ctx = createContext<AdminState | null>(null);

export function useAdminState() {
  const v = useContext(Ctx);
  if (!v) throw new Error("AdminStateProvider missing");
  return v;
}

export function AdminStateProvider({ children }: { children: ReactNode }) {
  const [feeYear, setFeeYear] = useState(DEFAULT_FEE_YEAR);
  const [modal, setModal] = useState<ModalState | null>(null);
  const closeModal = useCallback(() => setModal(null), []);

  useEffect(() => {
    if (!modal) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && closeModal();
    document.addEventListener("keydown", onKey);
    return () => document.removeEventListener("keydown", onKey);
  }, [modal, closeModal]);

  const value = useMemo(() => ({ feeYear, setFeeYear, modal, openModal: setModal, closeModal }), [feeYear, modal, closeModal]);
  return (
    <Ctx.Provider value={value}>
      {children}
      <div id="modalRoot">{modal && <Modals modal={modal} />}</div>
    </Ctx.Provider>
  );
}
