"use client";

import { useEffect, useState } from "react";
import { Check, Download, Pencil, Trash2, X } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { FormDrawer } from "@/components/form-drawer";
import { PageHeader } from "@/components/page-header";
import { RejectDrawer } from "@/components/reject-drawer";
import { StatusBadge } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { api, download, fetchAll, toQuery } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { dateTime, regStatusOptions, sportName, sportOptions, type Option } from "@/lib/labels";
import type { MraEvent, Page, Registration } from "@/lib/types";
import { EditDrawer } from "./edit-drawer";

const sport = (r: Registration) => [sportName(r.sportKind), r.sportYear].filter(Boolean).join(" ");

export default function RegistrationsPage() {
  const { get, set } = useQuery();
  const filters = { q: get("q"), eventId: get("eventId"), status: get("status"), sportKind: get("sportKind") };
  const list = useFetch<Page<Registration>>(`/registrations${toQuery({ ...filters, page: get("page", "1") })}`);
  const [events, setEvents] = useState<Option[]>([]);
  const [open, setOpen] = useState<Registration | null>(null);
  const [editing, setEditing] = useState<Registration | null>(null);
  const [approving, setApproving] = useState<Registration | null>(null);
  const [rejecting, setRejecting] = useState<Registration | null>(null);
  const confirm = useConfirm();

  useEffect(() => {
    fetchAll<MraEvent>("/events")
      .then((all) => setEvents(all.map((e) => ({ value: String(e.id), label: e.title }))))
      .catch(() => {}); // the list itself already shows connection errors
  }, []);

  const changed = () => {
    setOpen(null);
    list.reload();
  };

  async function remove(r: Registration) {
    if (!(await confirm({ title: "Бүртгэл устгах уу?", description: `${r.company.name} · ${r.teamName || r.event.title} бүрмөсөн устана.` }))) return;
    if (await run(() => api(`/registrations/${r.id}`, { method: "DELETE" }), "Бүртгэл устгагдлаа.")) changed();
  }

  return (
    <>
      <PageHeader title="Бүртгэлүүд">
        <Button variant="outline" size="lg" onClick={() => run(() => download(`/registrations/export${toQuery(filters)}`, "registrations.csv"), "CSV файл татагдлаа.")}><Download />CSV татах</Button>
      </PageHeader>
      <FilterBar>
        <SearchInput value={filters.q} onChange={(q) => set({ q })} placeholder="Баг, ахлагч, утас, компани…" />
        <SelectFilter label="Арга хэмжээ" value={filters.eventId} onChange={(eventId) => set({ eventId })} all="Бүх арга хэмжээ" options={events} />
        <SelectFilter label="Төлөв" value={filters.status} onChange={(status) => set({ status })} all="Бүх төлөв" options={regStatusOptions} />
        <SelectFilter label="Спорт" value={filters.sportKind} onChange={(sportKind) => set({ sportKind })} all="Бүх спорт" options={sportOptions} />
      </FilterBar>
      <DataTable
        {...list}
        rows={list.data?.items}
        rowKey={(r) => r.id}
        empty="Бүртгэл олдсонгүй."
        columns={[
          { header: "Компани", cell: (r) => <button className="text-left font-medium underline-offset-4 hover:underline" onClick={() => setOpen(r)}>{r.company.name}</button> },
          { header: "Арга хэмжээ", cell: (r) => <>{r.event.title}{r.sportKind && <span className="block text-xs text-muted-foreground">{sport(r)}</span>}</> },
          { header: "Баг", cell: (r) => <>{r.teamName || "—"}<span className="block text-xs text-muted-foreground">{r.gender} · {r.players.length} хүн</span></> },
          { header: "Огноо", cell: (r) => dateTime(r.createdAt) },
          { header: "Төлөв", cell: (r) => <StatusBadge status={r.status} /> },
        ]}
        actions={(r) => <Button variant="outline" onClick={() => setOpen(r)}>Харах</Button>}
      />
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />

      <Sheet open={!!open} onOpenChange={(o) => !o && setOpen(null)}>
        <SheetContent className="w-full! gap-0 sm:max-w-lg!">
          {open && (
            <>
              <SheetHeader className="border-b pr-12">
                <SheetTitle>{open.company.name}</SheetTitle>
                <SheetDescription>{open.event.title}</SheetDescription>
              </SheetHeader>
              <div className="min-h-0 flex-1 space-y-5 overflow-y-auto p-4">
                <dl className="grid grid-cols-2 gap-4">
                  {([
                    ["Төлөв", <StatusBadge key="s" status={open.status} />],
                    ["Илгээсэн", dateTime(open.createdAt)],
                    ...(open.sportKind ? [["Спорт", sport(open)]] : []),
                    ["Багийн нэр", open.teamName || "—"],
                    ["Ангилал", open.gender || "—"],
                    ["Ахлагч", open.captain || "—"],
                    ["Утас", open.phone ? <a key="p" className="underline underline-offset-4" href={`tel:${open.phone}`}>{open.phone}</a> : "—"],
                  ] as [string, React.ReactNode][]).map(([label, value]) => (
                    <div key={label} className="min-w-0"><dt className="text-xs text-muted-foreground">{label}</dt><dd className="mt-0.5 font-medium break-words">{value}</dd></div>
                  ))}
                </dl>
                <section>
                  <h3 className="mb-2 font-semibold">Тоглогчид / оролцогчид ({open.players.length})</h3>
                  <ol className="divide-y rounded-lg border">
                    {open.players.map((p, i) => (
                      <li key={i} className="flex gap-3 px-3 py-2"><span className="w-5 text-muted-foreground">{i + 1}</span><span className="flex-1">{p.name}</span><span className="text-muted-foreground">{p.sub}</span></li>
                    ))}
                  </ol>
                </section>
                {open.note && <section><h3 className="mb-1 font-semibold">Нэмэлт тайлбар</h3><p className="whitespace-pre-wrap">{open.note}</p></section>}
                {open.adminNote && <section><h3 className="mb-1 font-semibold">Админы тайлбар</h3><p className="whitespace-pre-wrap">{open.adminNote}</p></section>}
              </div>
              <div className="flex flex-wrap justify-end gap-2 border-t p-4">
                <Button variant="ghost" size="lg" className="mr-auto text-destructive hover:text-destructive" onClick={() => remove(open)}><Trash2 />Устгах</Button>
                <Button variant="outline" size="lg" onClick={() => setEditing(open)}><Pencil />Засах</Button>
                {open.status !== "rejected" && <Button variant="outline" size="lg" onClick={() => setRejecting(open)}><X />Татгалзах</Button>}
                {open.status !== "approved" && <Button size="lg" onClick={() => setApproving(open)}><Check />Батлах</Button>}
              </div>
            </>
          )}
        </SheetContent>
      </Sheet>
      <FormDrawer
        open={!!approving}
        onClose={() => setApproving(null)}
        onSaved={changed}
        title="Бүртгэл батлах"
        description={approving ? `${approving.company.name} · ${approving.event.title}` : undefined}
        fields={[{ name: "adminNote", label: "Тайлбар (заавал биш)", type: "textarea", hint: "Энэ тайлбарыг компанийн HR харна." }]}
        initial={{ adminNote: "" }}
        submitLabel="Батлах"
        success="Бүртгэл батлагдлаа."
        onSubmit={(body) => api(`/registrations/${approving!.id}/approve`, { method: "POST", body })}
      />
      <EditDrawer
        reg={editing}
        onClose={() => setEditing(null)}
        onSaved={(saved) => {
          setOpen((o) => (o ? { ...o, ...saved } : o));
          list.reload();
        }}
      />
      <RejectDrawer reg={rejecting} onClose={() => setRejecting(null)} onSaved={changed} />
    </>
  );
}
