"use client";

import { useState } from "react";
import { toast } from "sonner";
import { FileUpload } from "@/components/file-upload";
import { FormDrawer, type Field } from "@/components/form-drawer";
import { api, imageUrl } from "@/lib/api";
import { categoryOptions, eventStatusOptions, type Option } from "@/lib/labels";
import type { MraEvent } from "@/lib/types";

const same = (v: string, label: string): Option => ({ value: v, label });
const kinds = [same("", "Энгийн"), same("travel", "Аялал"), same("expo", "Үзэсгэлэн"), same("training", "Сургалт"), same("nomination", "Нэр дэвшүүлэх"), same("sports", "Спортын тэмцээн (төрөл сонгоно)")];
const themes = [same("", "Үндсэн"), same("sport", "Спорт"), same("expo", "Үзэсгэлэн"), same("road", "Зам"), same("study", "Сургалт"), same("ball", "Бөмбөг"), same("volley", "Волейбол")];

// Never lose a value the list does not know
const withCurrent = (list: Option[], value?: string) => (value && !list.some((o) => o.value === value) ? [...list, same(value, value)] : list);

const fields = (event?: MraEvent): Field[] => [
  { name: "title", label: "Гарчиг", required: true },
  { name: "subtitle", label: "Дэд гарчиг" },
  { name: "category", label: "Ангилал", type: "select", options: categoryOptions, half: true },
  { name: "status", label: "Төлөв", type: "select", options: eventStatusOptions, half: true },
  { name: "kind", label: "Төрөл", type: "select", options: withCurrent(kinds, event?.kind), half: true },
  { name: "theme", label: "Өнгө", type: "select", options: withCurrent(themes, event?.theme), half: true },
  { name: "emoji", label: "Эможи", half: true, placeholder: "🏆" },
  { name: "sortOrder", label: "Дараалал", type: "number", required: true, half: true, step: "1", hint: "Бага тоо эхэнд гарна." },
  { name: "date", label: "Огноо", half: true, placeholder: "2026.11.21–26" },
  { name: "venue", label: "Байршил", half: true },
  { name: "requiresDues", label: "Татвар шаардах", type: "switch", half: true },
  { name: "demo", label: "Демо", type: "switch", half: true },
  { name: "summary", label: "Товч", type: "textarea" },
  { name: "details", label: "Дэлгэрэнгүй", type: "textarea" },
  { name: "requirements", label: "Шаардлага", type: "textarea" },
  { name: "source", label: "Эх сурвалж", placeholder: "https://…" },
];

export function EventDrawer({ event, onClose, onSaved }: { event: MraEvent | "new" | null; onClose: () => void; onSaved: () => void }) {
  const current = event && event !== "new" ? event : undefined;
  const [file, setFile] = useState<File | null>(null);
  const [removed, setRemoved] = useState(false);

  function close() {
    setFile(null);
    setRemoved(false);
    onClose();
  }

  async function save(body: Record<string, unknown>) {
    const saved = current
      ? await api<MraEvent>(`/events/${current.id}`, { method: "PUT", body })
      : await api<MraEvent>("/events", { method: "POST", body });
    // The event is already saved here. Do not throw, or pressing save again would create it twice.
    try {
      if (file) {
        const form = new FormData();
        form.append("image", file);
        await api(`/events/${saved.id}/image`, { method: "POST", body: form });
      } else if (removed && current?.image) {
        await api(`/events/${saved.id}/image`, { method: "DELETE" });
      }
    } catch (e) {
      toast.error(`Мэдээлэл хадгалагдсан ч зураг өөрчлөгдсөнгүй: ${e instanceof Error ? e.message : ""}`);
    }
  }

  return (
    <FormDrawer
      open={!!event}
      onClose={close}
      onSaved={onSaved}
      title={current ? "Арга хэмжээ засах" : "Арга хэмжээ нэмэх"}
      fields={fields(current)}
      initial={current ? { ...current } : { category: "other", status: "upcoming", sortOrder: 0 }}
      onSubmit={save}
    >
      <FileUpload current={imageUrl(current?.image ?? "")} file={file} removed={removed} onChange={(f, r) => { setFile(f); setRemoved(r); }} />
    </FormDrawer>
  );
}
