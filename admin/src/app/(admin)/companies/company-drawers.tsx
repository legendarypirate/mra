"use client";

import { FormDrawer, type Field } from "@/components/form-drawer";
import { api } from "@/lib/api";
import type { Company } from "@/lib/types";

const base: Field[] = [
  { name: "name", label: "Компанийн нэр", required: true },
  { name: "username", label: "HR нэвтрэх нэр", required: true, hint: "Латин үсэг, тоо, цэг, зураас." },
  { name: "contact", label: "Холбоо барих" },
  { name: "email", label: "И-мэйл", type: "email" },
  { name: "active", label: "Идэвхтэй (нэвтрэх эрхтэй)", type: "switch" },
];
const password: Field = { name: "password", label: "HR нууц үг", type: "password", required: true, hint: "Хамгийн багадаа 6 тэмдэгт." };

export function CompanyDrawer({ company, onClose, onSaved }: { company: Company | "new" | null; onClose: () => void; onSaved: () => void }) {
  const isNew = company === "new";
  return (
    <FormDrawer
      open={!!company}
      onClose={onClose}
      onSaved={onSaved}
      title={isNew ? "Компани нэмэх" : "Компани засах"}
      fields={isNew ? [...base.slice(0, 2), password, ...base.slice(2)] : base}
      initial={isNew ? { active: true } : { ...company }}
      onSubmit={(body) => (isNew ? api("/companies", { method: "POST", body }) : api(`/companies/${(company as Company).id}`, { method: "PUT", body }))}
    />
  );
}

export function PasswordDrawer({ company, onClose }: { company: Company | null; onClose: () => void }) {
  return (
    <FormDrawer
      open={!!company}
      onClose={onClose}
      onSaved={() => {}}
      title="HR нууц үг солих"
      description={company ? `${company.name} · ${company.username}` : undefined}
      fields={[{ ...password, label: "Шинэ нууц үг" }]}
      initial={{}}
      success="Нууц үг шинэчлэгдлээ."
      onSubmit={(body) => api(`/companies/${company!.id}/reset-password`, { method: "POST", body })}
    />
  );
}
