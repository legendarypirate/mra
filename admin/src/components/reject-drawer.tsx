"use client";

import { FormDrawer } from "@/components/form-drawer";
import { api } from "@/lib/api";
import type { Registration } from "@/lib/types";

export function RejectDrawer({ reg, onClose, onSaved }: { reg: Registration | null; onClose: () => void; onSaved: () => void }) {
  return (
    <FormDrawer
      open={!!reg}
      onClose={onClose}
      onSaved={onSaved}
      title="Бүртгэлээс татгалзах"
      description={reg ? `${reg.company.name} · ${reg.event.title}` : undefined}
      fields={[{ name: "adminNote", label: "Татгалзсан шалтгаан", type: "textarea", required: true, hint: "Энэ тайлбарыг компанийн HR харна." }]}
      initial={{ adminNote: reg?.adminNote }}
      submitLabel="Татгалзах"
      success="Бүртгэлээс татгалзлаа."
      onSubmit={(body) => api(`/registrations/${reg!.id}/reject`, { method: "POST", body })}
    />
  );
}
