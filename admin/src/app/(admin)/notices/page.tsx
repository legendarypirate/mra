"use client";

import { useState } from "react";
import { Plus } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { FormDrawer, type Field } from "@/components/form-drawer";
import { PageHeader } from "@/components/page-header";
import { DeleteButton, EditButton } from "@/components/row-actions";
import { Tag } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { format } from "date-fns";
import { api, toQuery } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { audienceName, audienceOptions } from "@/lib/labels";
import type { Notice, Page } from "@/lib/types";

const fields: Field[] = [
  { name: "title", label: "Гарчиг", required: true },
  { name: "body", label: "Агуулга", type: "textarea", required: true },
  { name: "date", label: "Огноо", half: true, placeholder: "2026.10.06" },
  { name: "audience", label: "Хүлээн авагч", type: "select", options: audienceOptions, half: true },
  { name: "official", label: "Албан ёсны", type: "switch", half: true },
  { name: "published", label: "Нийтэлсэн", type: "switch", half: true },
];

export default function NoticesPage() {
  const { get, set } = useQuery();
  const list = useFetch<Page<Notice>>(`/notices${toQuery({ q: get("q"), audience: get("audience"), published: get("published"), page: get("page", "1"), limit: 15 })}`);
  const [editing, setEditing] = useState<Notice | "new" | null>(null);
  const confirm = useConfirm();
  const current = editing && editing !== "new" ? editing : undefined;

  async function remove(n: Notice) {
    if (!(await confirm({ title: "Мэдэгдэл устгах уу?", description: `«${n.title}» бүрмөсөн устана.` }))) return;
    if (await run(() => api(`/notices/${n.id}`, { method: "DELETE" }), "Мэдэгдэл устгагдлаа.")) list.reload();
  }

  return (
    <>
      <PageHeader title="Мэдэгдэл"><Button size="lg" onClick={() => setEditing("new")}><Plus />Мэдэгдэл нэмэх</Button></PageHeader>
      <FilterBar>
        <SearchInput value={get("q")} onChange={(q) => set({ q })} placeholder="Гарчиг, агуулга…" />
        <SelectFilter label="Хүлээн авагч" value={get("audience")} onChange={(audience) => set({ audience })} all="Бүх хүлээн авагч" options={audienceOptions} />
        <SelectFilter label="Нийтлэл" value={get("published")} onChange={(published) => set({ published })} all="Бүгд" options={[{ value: "true", label: "Нийтэлсэн" }, { value: "false", label: "Ноорог" }]} />
      </FilterBar>
      <DataTable
        {...list}
        rows={list.data?.items}
        rowKey={(n) => n.id}
        empty="Мэдэгдэл олдсонгүй."
        columns={[
          { header: "Мэдэгдэл", cell: (n) => <div className="max-w-xl"><p className="font-medium">{n.title}</p><p className="line-clamp-2 text-sm text-muted-foreground">{n.body}</p></div> },
          { header: "Огноо", cell: (n) => n.date || "—" },
          { header: "Хүлээн авагч", cell: (n) => <Tag tone={n.audience === "hr" ? "blue" : "gray"}>{audienceName(n.audience)}</Tag> },
          { header: "Албан ёсны", cell: (n) => (n.official ? <Tag tone="green">Албан ёсны</Tag> : "—") },
          { header: "Төлөв", cell: (n) => <Tag tone={n.published ? "green" : "amber"}>{n.published ? "Нийтэлсэн" : "Ноорог"}</Tag> },
        ]}
        actions={(n) => <><EditButton onClick={() => setEditing(n)} /><DeleteButton onClick={() => remove(n)} /></>}
      />
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />
      <FormDrawer
        open={!!editing}
        onClose={() => setEditing(null)}
        onSaved={list.reload}
        title={current ? "Мэдэгдэл засах" : "Мэдэгдэл нэмэх"}
        fields={fields}
        initial={current ? { ...current } : { audience: "public", published: true, date: format(new Date(), "yyyy.MM.dd") }}
        onSubmit={(body) => (current ? api(`/notices/${current.id}`, { method: "PUT", body }) : api("/notices", { method: "POST", body }))}
      />
    </>
  );
}
