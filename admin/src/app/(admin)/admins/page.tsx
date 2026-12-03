"use client";

import { useState } from "react";
import { Plus } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { FilterBar, SearchInput } from "@/components/filters";
import { FormDrawer, type Field } from "@/components/form-drawer";
import { PageHeader } from "@/components/page-header";
import { DeleteButton, EditButton } from "@/components/row-actions";
import { EmptyState } from "@/components/states";
import { ActiveBadge, Tag } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { api, toQuery } from "@/lib/api";
import { useAdmin } from "@/lib/auth";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { roleName, roleOptions } from "@/lib/labels";
import type { Admin, Page } from "@/lib/types";

const fields = (isNew: boolean): Field[] => [
  { name: "name", label: "Нэр", required: true },
  { name: "username", label: "Нэвтрэх нэр", required: true, hint: "Латин үсэг, тоо, цэг, зураас." },
  { name: "password", label: isNew ? "Нууц үг" : "Шинэ нууц үг", type: "password", required: isNew, hint: isNew ? "Хамгийн багадаа 8 тэмдэгт." : "Солихгүй бол хоосон үлдээнэ. Хамгийн багадаа 8 тэмдэгт. Солиход бүх төхөөрөмжөөс гарна." },
  { name: "role", label: "Эрх", type: "select", options: roleOptions },
  { name: "active", label: "Идэвхтэй", type: "switch" },
];

export default function AdminsPage() {
  const me = useAdmin();
  if (me.role !== "superadmin") return <EmptyState title="Энэ хуудсыг зөвхөн супер админ үзнэ." />;
  return <Admins me={me} />;
}

function Admins({ me }: { me: Admin }) {
  const { get, set } = useQuery();
  const list = useFetch<Page<Admin>>(`/admins${toQuery({ q: get("q"), page: get("page", "1") })}`);
  const [editing, setEditing] = useState<Admin | "new" | null>(null);
  const confirm = useConfirm();
  const current = editing && editing !== "new" ? editing : undefined;

  async function remove(a: Admin) {
    if (!(await confirm({ title: "Админ устгах уу?", description: `${a.name} (${a.username}) бүрмөсөн устана.` }))) return;
    if (await run(() => api(`/admins/${a.id}`, { method: "DELETE" }), "Админ устгагдлаа.")) list.reload();
  }

  return (
    <>
      <PageHeader title="Админууд"><Button size="lg" onClick={() => setEditing("new")}><Plus />Админ нэмэх</Button></PageHeader>
      <FilterBar><SearchInput value={get("q")} onChange={(q) => set({ q })} placeholder="Нэр, нэвтрэх нэр…" /></FilterBar>
      <DataTable
        {...list}
        rows={list.data?.items}
        rowKey={(a) => a.id}
        empty="Админ олдсонгүй."
        columns={[
          { header: "Нэр", cell: (a) => <span className="font-medium">{a.name}{a.id === me.id && <span className="font-normal text-muted-foreground"> (та)</span>}</span> },
          { header: "Нэвтрэх нэр", cell: (a) => a.username },
          { header: "Эрх", cell: (a) => <Tag tone={a.role === "superadmin" ? "blue" : "gray"}>{roleName(a.role)}</Tag> },
          { header: "Төлөв", cell: (a) => <ActiveBadge active={a.active} /> },
        ]}
        actions={(a) => <><EditButton onClick={() => setEditing(a)} />{a.id !== me.id && <DeleteButton onClick={() => remove(a)} />}</>}
      />
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />
      <FormDrawer
        open={!!editing}
        onClose={() => setEditing(null)}
        onSaved={list.reload}
        title={current ? "Админ засах" : "Админ нэмэх"}
        fields={fields(!current)}
        initial={current ? { ...current } : { role: "staff", active: true }}
        onSubmit={({ password, ...rest }) => {
          const body = password ? { ...rest, password } : rest;
          return current ? api(`/admins/${current.id}`, { method: "PUT", body }) : api("/admins", { method: "POST", body });
        }}
      />
    </>
  );
}
