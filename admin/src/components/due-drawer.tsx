"use client";

import { FormDrawer, type Field } from "@/components/form-drawer";
import { api } from "@/lib/api";
import { feeOptions, yearOptions } from "@/lib/labels";
import type { Due } from "@/lib/types";

const fields: Field[] = [
  { name: "amount", label: "Дүн (₮)", type: "number", required: true, half: true },
  { name: "status", label: "Төлөв", type: "select", options: feeOptions, half: true },
  { name: "dueDate", label: "Төлөх хугацаа", type: "date", half: true },
  { name: "paidDate", label: "Төлсөн огноо", type: "date", half: true },
  { name: "reference", label: "Гүйлгээний утга / баримтын дугаар" },
];

// due === "new": the admin also picks the year
export function DueDrawer({ due, companyId, companyName, usedYears = [], onClose, onSaved }: {
  due: Due | "new" | null; companyId?: number; companyName?: string; usedYears?: number[]; onClose: () => void; onSaved: () => void;
}) {
  const isNew = due === "new";
  const free = yearOptions.filter((o) => !usedYears.includes(Number(o.value)));
  return (
    <FormDrawer
      open={!!due}
      onClose={onClose}
      onSaved={onSaved}
      title={isNew ? "Татвар нэмэх" : `${due?.year ?? ""} оны татвар`}
      description={companyName}
      fields={isNew ? [{ name: "year", label: "Он", type: "select", options: free }, ...fields] : fields}
      initial={isNew ? { status: "unpaid", amount: "" } : { ...due }}
      onSubmit={({ year, ...body }) => api(`/companies/${companyId}/dues/${isNew ? year : due!.year}`, { method: "PUT", body })}
    />
  );
}
