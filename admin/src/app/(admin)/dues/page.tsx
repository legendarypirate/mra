"use client";

import { useState } from "react";
import Link from "next/link";
import { Check, X } from "lucide-react";
import { ApproveDueDialog } from "@/components/approve-due-dialog";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { DueDrawer } from "@/components/due-drawer";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { PageHeader } from "@/components/page-header";
import { EditButton } from "@/components/row-actions";
import { FeeBadge } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { api, toQuery } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { feeOptions, money, thisYear, yearOptions } from "@/lib/labels";
import type { Due, Page } from "@/lib/types";

export default function DuesPage() {
  const { get, set } = useQuery();
  const year = get("year", String(thisYear));
  const list = useFetch<Page<Due>>(`/dues${toQuery({ year: year === "all" ? "" : year, status: get("status"), q: get("q"), page: get("page", "1") })}`);
  const [editing, setEditing] = useState<Due | null>(null);
  const [approving, setApproving] = useState<Due | null>(null);
  const confirm = useConfirm();

  async function reject(d: Due) {
    const agreed = await confirm({
      title: "Баримтаас татгалзах уу?",
      description: `${d.company?.name} · ${d.year} он · Баримт: ${d.reference || "—"}. Төлөв «Төлөөгүй» болно.`,
      action: "Татгалзах",
    });
    if (!agreed) return;
    await run(() => api(`/dues/${d.id}/reject`, { method: "POST" }), "Баримтаас татгалзлаа.");
    list.reload();
  }

  return (
    <>
      <PageHeader title="Гишүүнчлэлийн татвар" />
      <FilterBar>
        <SearchInput value={get("q")} onChange={(q) => set({ q })} placeholder="Компанийн нэр…" />
        <SelectFilter label="Он" value={year} onChange={(y) => set({ year: y })} options={[...yearOptions, { value: "all", label: "Бүх он" }]} />
        <SelectFilter label="Төлөв" value={get("status")} onChange={(status) => set({ status })} all="Бүх төлөв" options={feeOptions} />
      </FilterBar>
      <DataTable
        {...list}
        rows={list.data?.items}
        rowKey={(d) => `${d.companyId}-${d.year}`}
        empty="Татварын мэдээлэл олдсонгүй."
        columns={[
          { header: "Компани", cell: (d) => <Link href={`/companies/${d.companyId}`} className="font-medium underline-offset-4 hover:underline">{d.company?.name}</Link> },
          { header: "Он", cell: (d) => d.year },
          { header: "Дүн", cell: (d) => money(d.amount) },
          { header: "Төлөв", cell: (d) => <FeeBadge status={d.status} /> },
          { header: "Төлөх хугацаа", cell: (d) => d.dueDate || "—" },
          { header: "Төлсөн огноо", cell: (d) => d.paidDate || "—" },
          { header: "Баримт", cell: (d) => d.reference || "—" },
        ]}
        actions={(d) => (
          <>
            {d.status === "pending" && (
              <>
                <Button variant="outline" onClick={() => setApproving(d)}><Check className="text-tag-green" />Батлах</Button>
                <Button variant="ghost" size="icon" aria-label="Татгалзах" title="Татгалзах" onClick={() => reject(d)}><X className="text-destructive" /></Button>
              </>
            )}
            <EditButton onClick={() => setEditing(d)} />
          </>
        )}
      />
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />
      <ApproveDueDialog due={approving} onClose={() => setApproving(null)} onDone={list.reload} />
      <DueDrawer due={editing} companyId={editing?.companyId} companyName={editing?.company?.name} onClose={() => setEditing(null)} onSaved={list.reload} />
    </>
  );
}
