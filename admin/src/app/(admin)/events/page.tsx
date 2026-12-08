"use client";

import { useState } from "react";
import Image from "next/image";
import Link from "next/link";
import { LayoutGrid, List, Plus } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { DataTable, Pagination } from "@/components/data-table";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { PageHeader } from "@/components/page-header";
import { DeleteButton, EditButton } from "@/components/row-actions";
import { StatusBadge, Tag } from "@/components/status-badge";
import { EmptyState, ErrorState } from "@/components/states";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { api, imageUrl, toQuery } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { categoryOptions, catName, eventStatusOptions } from "@/lib/labels";
import { useLocal, writeLocal } from "@/lib/storage";
import type { MraEvent, Page } from "@/lib/types";
import { EventDrawer } from "./event-drawer";

const VIEW = "mra-admin-events-view";

// themeGradient() in app/lib/theme.dart
const gradients: Record<string, string> = {
  sport: "linear-gradient(135deg,#0e2745,#17466b 59%,#31707c)",
  expo: "linear-gradient(135deg,#112844,#2d4c66 64%,#415e71)",
  road: "linear-gradient(135deg,#23334d,#3e5473 67%,#5b7880)",
  study: "linear-gradient(135deg,#15364b,#23646b 67%,#387b80)",
  ball: "linear-gradient(135deg,#112642,#21547a 65%,#376887)",
  volley: "linear-gradient(135deg,#1a3965,#3c6ca8)",
};
const gradient = (theme: string) => gradients[theme] ?? "linear-gradient(135deg,#0a1d35,#122747)";

function Thumb({ event, className }: { event: MraEvent; className: string }) {
  return (
    <div className={`relative flex shrink-0 items-center justify-center overflow-hidden ${className}`} style={{ background: gradient(event.theme) }}>
      {event.image
        ? <Image src={imageUrl(event.image)} alt="" fill unoptimized sizes="400px" className="object-cover" />
        : <span aria-hidden="true">{event.emoji}</span>}
    </div>
  );
}

const Flags = ({ event }: { event: MraEvent }) => (
  <>{event.requiresDues && <Tag tone="blue">Татвар шаардана</Tag>}{event.demo && <Tag tone="amber">Демо</Tag>}</>
);

export default function EventsPage() {
  const { get, set } = useQuery();
  const list = useFetch<Page<MraEvent>>(`/events${toQuery({ q: get("q"), category: get("category"), status: get("status"), page: get("page", "1"), limit: 12 })}`);
  const cards = useLocal(VIEW) === "cards";
  const [editing, setEditing] = useState<MraEvent | "new" | null>(null);
  const confirm = useConfirm();

  async function remove(e: MraEvent) {
    if (!(await confirm({ title: "Арга хэмжээ устгах уу?", description: `«${e.title}» бүрмөсөн устана.` }))) return;
    if (await run(() => api(`/events/${e.id}`, { method: "DELETE" }), "Арга хэмжээ устгагдлаа.")) list.reload();
  }

  const actions = (e: MraEvent) => (
    <>
      <Button variant="ghost" asChild><Link href={`/registrations?eventId=${e.id}`}>Бүртгэл</Link></Button>
      <EditButton onClick={() => setEditing(e)} />
      <DeleteButton onClick={() => remove(e)} />
    </>
  );

  return (
    <>
      <PageHeader title="Арга хэмжээ"><Button size="lg" onClick={() => setEditing("new")}><Plus />Арга хэмжээ нэмэх</Button></PageHeader>
      <FilterBar>
        <SearchInput value={get("q")} onChange={(q) => set({ q })} placeholder="Гарчиг, огноо, байршил…" />
        <SelectFilter label="Ангилал" value={get("category")} onChange={(category) => set({ category })} all="Бүх ангилал" options={categoryOptions} />
        <SelectFilter label="Төлөв" value={get("status")} onChange={(status) => set({ status })} all="Бүх төлөв" options={eventStatusOptions} />
        <div className="flex gap-1 sm:ml-auto">
          <Button variant={cards ? "ghost" : "secondary"} size="icon-lg" aria-label="Хүснэгт" aria-pressed={!cards} onClick={() => writeLocal(VIEW, null)}><List /></Button>
          <Button variant={cards ? "secondary" : "ghost"} size="icon-lg" aria-label="Карт" aria-pressed={cards} onClick={() => writeLocal(VIEW, "cards")}><LayoutGrid /></Button>
        </div>
      </FilterBar>
      {cards ? (
        list.error ? <ErrorState message={list.error} retry={list.reload} />
          : list.data && !list.data.items.length ? <div className="rounded-xl border bg-card"><EmptyState title="Арга хэмжээ олдсонгүй." /></div>
            : (
              <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {!list.data && [0, 1, 2].map((i) => <li key={i}><Skeleton className="h-72 rounded-xl" /></li>)}
                {list.data?.items.map((e) => (
                  <li key={e.id} className="flex flex-col overflow-hidden rounded-xl border bg-card">
                    <Thumb event={e} className="h-32 text-5xl" />
                    <div className="flex-1 space-y-2 p-4">
                      <div className="flex flex-wrap gap-1.5"><StatusBadge status={e.status} /><Flags event={e} /></div>
                      <h2 className="font-semibold">{e.title}</h2>
                      <p className="line-clamp-2 text-sm text-muted-foreground">{e.summary}</p>
                      <p className="text-sm">{[catName(e.category), e.date, e.venue].filter(Boolean).join(" · ")}</p>
                    </div>
                    <div className="flex justify-end gap-1 border-t p-2">{actions(e)}</div>
                  </li>
                ))}
              </ul>
            )
      ) : (
        <DataTable
          {...list}
          rows={list.data?.items}
          rowKey={(e) => e.id}
          empty="Арга хэмжээ олдсонгүй."
          columns={[
            {
              header: "Арга хэмжээ",
              cell: (e) => (
                <div className="flex items-center gap-3">
                  <Thumb event={e} className="size-11 rounded-lg text-xl" />
                  <div className="min-w-0"><p className="font-medium">{e.title}</p><p className="text-xs text-muted-foreground">{e.subtitle}</p></div>
                </div>
              ),
            },
            { header: "Ангилал", cell: (e) => catName(e.category) },
            { header: "Огноо", cell: (e) => e.date || "—" },
            { header: "Төлөв", cell: (e) => <div className="flex flex-wrap justify-end gap-1 md:justify-start"><StatusBadge status={e.status} /><Flags event={e} /></div> },
          ]}
          actions={actions}
        />
      )}
      <Pagination data={list.data} onPage={(p) => set({ page: String(p) })} />
      <EventDrawer event={editing} onClose={() => setEditing(null)} onSaved={list.reload} />
    </>
  );
}
