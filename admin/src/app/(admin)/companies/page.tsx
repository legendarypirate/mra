"use client";

import { useState } from "react";
import Link from "next/link";
import { KeyRound, Plus } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { PageHeader } from "@/components/page-header";
import { DeleteButton, EditButton } from "@/components/row-actions";
import { ActiveBadge } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { api, toQuery } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import type { Company, Page } from "@/lib/types";
import { CompanyDrawer, PasswordDrawer } from "./company-drawers";

export default function CompaniesPage() {
  const { get, set } = useQuery();
  const list = useFetch<Page<Company>>(`/companies${toQuery({ q: get("q"), active: get("active"), page: get("page", "1"), limit: 15 })}`);
  const [editing, setEditing] = useState<Company | "new" | null>(null);
  const [resetting, setResetting] = useState<Company | null>(null);
  const confirm = useConfirm();

  async function remove(c: Company) {
    if (!(await confirm({ title: "Компани устгах уу?", description: `${c.name} бүрмөсөн устана.` }))) return;
    if (await run(() => api(`/companies/${c.id}`, { method: "DELETE" }), "Компани устгагдлаа.")) list.reload();
  }

  return (
    <>
      <PageHeader title="Гишүүн компаниуд"><Button size="lg" onClick={() => setEditing("new")}><Plus />Компани нэмэх</Button></PageHeader>
      <FilterBar>
        <SearchInput value={get("q")} onChange={(q) => set({ q })} placeholder="Нэр, нэвтрэх нэр, и-мэйл…" />
        <SelectFilter label="Төлөв" value={get("active")} onChange={(active) => set({ active })} all="Бүх төлөв" options={[{ value: "true", label: "Идэвхтэй" }, { value: "false", label: "Идэвхгүй" }]} />
      </FilterBar>
      <DataTable
        {...list}
        rows={list.data?.items}
        rowKey={(c) => c.id}
        empty="Компани олдсонгүй."
        columns={[
          { header: "Компани", cell: (c) => <Link href={`/companies/${c.id}`} className="font-medium underline-offset-4 hover:underline">{c.name}</Link> },
          { header: "Нэвтрэх нэр", cell: (c) => c.username },
          { header: "Холбоо барих", cell: (c) => c.contact || "—" },
          { header: "И-мэйл", cell: (c) => c.email || "—" },
          { header: "Төлөв", cell: (c) => <ActiveBadge active={c.active} /> },
        ]}
        actions={(c) => (
          <>
            <Button variant="ghost" size="icon" aria-label="Нууц үг солих" title="Нууц үг солих" onClick={() => setResetting(c)}><KeyRound /></Button>
            <EditButton onClick={() => setEditing(c)} />
            <DeleteButton onClick={() => remove(c)} />
          </>
        )}
      />
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />
      <CompanyDrawer company={editing} onClose={() => setEditing(null)} onSaved={list.reload} />
      <PasswordDrawer company={resetting} onClose={() => setResetting(null)} />
    </>
  );
}
