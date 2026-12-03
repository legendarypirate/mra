"use client";

import { useState } from "react";
import { CalendarDays, MapPin, Pencil, Plus } from "lucide-react";
import { useConfirm } from "@/components/confirm";
import { FilterBar, SearchInput, SelectFilter } from "@/components/filters";
import { FormDrawer, type Field } from "@/components/form-drawer";
import { PageHeader } from "@/components/page-header";
import { DeleteButton, EditButton } from "@/components/row-actions";
import { EmptyState, ErrorState } from "@/components/states";
import { StatusBadge } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Tabs, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { api } from "@/lib/api";
import { run, useFetch, useQuery } from "@/lib/hooks";
import { eventStatusOptions, sportName, sportOptions, stageOptions, thisYear, yearOptions } from "@/lib/labels";
import type { SportInfo, SportMatch } from "@/lib/types";
import { cn } from "@/lib/utils";

const infoFields: Field[] = [
  { name: "status", label: "Төлөв", type: "select", options: eventStatusOptions },
  { name: "date", label: "Огноо" },
  { name: "venue", label: "Байршил" },
];
const matchFields: Field[] = [
  { name: "stage", label: "Шат", type: "select", options: stageOptions, half: true },
  { name: "zone", label: "Зон", half: true, placeholder: "A", hint: "Зоны тоглолтод бөглөнө." },
  { name: "teamA", label: "Баг 1", required: true, half: true },
  { name: "scoreA", label: "Оноо", type: "number", required: true, half: true },
  { name: "teamB", label: "Баг 2", required: true, half: true },
  { name: "scoreB", label: "Оноо", type: "number", required: true, half: true },
  { name: "when", label: "Хэзээ", placeholder: "2026.12.05 14:00" },
];

function MatchRow({ match: m, actions }: { match: SportMatch; actions: React.ReactNode }) {
  const win = (a: number, b: number) => cn("min-w-0 flex-1 break-words", a > b && "font-bold");
  return (
    <li className="flex flex-wrap items-center gap-x-4 gap-y-1 px-4 py-2 text-sm">
      <div className="flex min-w-0 flex-1 basis-64 items-center gap-3">
        <span className={cn(win(m.scoreA, m.scoreB), "text-right")}>{m.teamA}</span>
        <span className="shrink-0 rounded-md bg-muted px-2.5 py-1 font-bold tabular-nums">{m.scoreA} : {m.scoreB}</span>
        <span className={win(m.scoreB, m.scoreA)}>{m.teamB}</span>
      </div>
      <span className="w-36 text-muted-foreground">{m.when}</span>
      <div className="ml-auto flex gap-1">{actions}</div>
    </li>
  );
}

export default function SportsPage() {
  const { get, set } = useQuery();
  const kind = get("kind", "billiards");
  const year = get("year", String(thisYear));
  const q = get("q").toLowerCase();
  const stage = get("stage");
  const base = `/sports/${encodeURIComponent(kind)}`;
  const info = useFetch<SportInfo>(`${base}/info?year=${encodeURIComponent(year)}`);
  const matches = useFetch<{ items: SportMatch[] }>(`${base}/matches?year=${encodeURIComponent(year)}`);
  const [editInfo, setEditInfo] = useState(false);
  const [editing, setEditing] = useState<SportMatch | "new" | null>(null);
  const confirm = useConfirm();
  const current = editing && editing !== "new" ? editing : undefined;

  const shown = matches.data?.items.filter((m) => (!stage || m.stage === stage) && (!q || `${m.teamA} ${m.teamB}`.toLowerCase().includes(q)));
  const groups = stageOptions
    .map((s) => ({ ...s, rows: shown?.filter((m) => m.stage === s.value) ?? [] }))
    .filter((s) => s.rows.length);

  async function remove(m: SportMatch) {
    if (!(await confirm({ title: "Тоглолт устгах уу?", description: `${m.teamA} – ${m.teamB}` }))) return;
    if (await run(() => api(`${base}/matches/${m.id}`, { method: "DELETE" }), "Тоглолт устгагдлаа.")) matches.reload();
  }
  const actions = (m: SportMatch) => <><EditButton onClick={() => setEditing(m)} /><DeleteButton onClick={() => remove(m)} /></>;

  return (
    <>
      <PageHeader title="Спорт">
        <SelectFilter label="Он" value={year} onChange={(y) => set({ year: y })} options={yearOptions} />
        <Button size="lg" onClick={() => setEditing("new")}><Plus />Тоглолт нэмэх</Button>
      </PageHeader>
      <Tabs value={kind} onValueChange={(k) => set({ kind: k, q: "", stage: "" })} className="mb-4">
        <div className="overflow-x-auto"><TabsList className="h-10!">{sportOptions.map((s) => <TabsTrigger key={s.value} value={s.value} className="px-3">{s.label}</TabsTrigger>)}</TabsList></div>
      </Tabs>

      <section className="mb-6 rounded-xl border bg-card p-4">
        {info.error ? <ErrorState message={info.error} retry={info.reload} /> : !info.data ? <Skeleton className="h-12" /> : (
          <div className="flex flex-wrap items-center gap-x-6 gap-y-3">
            <h2 className="font-semibold">{sportName(kind)} {year}</h2>
            <StatusBadge status={info.data.status} />
            <span className="flex items-center gap-2 text-sm"><CalendarDays className="size-4 text-muted-foreground" />{info.data.date || "—"}</span>
            <span className="flex items-center gap-2 text-sm"><MapPin className="size-4 text-muted-foreground" />{info.data.venue || "—"}</span>
            <Button variant="outline" className="ml-auto" onClick={() => setEditInfo(true)}><Pencil />Мэдээлэл засах</Button>
          </div>
        )}
      </section>

      <FilterBar>
        <SearchInput key={kind} value={get("q")} onChange={(v) => set({ q: v })} placeholder="Багийн нэр…" />
        <SelectFilter label="Шат" value={stage} onChange={(s) => set({ stage: s })} all="Бүх шат" options={stageOptions} />
      </FilterBar>

      {matches.error ? <ErrorState message={matches.error} retry={matches.reload} />
        : !shown ? <div className="space-y-3"><Skeleton className="h-16" /><Skeleton className="h-16" /><Skeleton className="h-16" /></div>
          : !groups.length ? <div className="rounded-xl border bg-card"><EmptyState title="Тоглолт алга." /></div>
            : groups.map((g) => (
              <section key={g.value} className="mb-5 overflow-hidden rounded-xl border bg-card">
                <h2 className="border-b bg-muted/60 px-4 py-2.5 font-semibold">{g.label}</h2>
                {g.value === "zones" ? (
                  [...new Set(g.rows.map((m) => m.zone))].sort().map((zone) => (
                    <div key={zone} className="border-b last:border-b-0">
                      <h3 className="px-4 pt-3 text-sm font-semibold text-muted-foreground">{zone ? `${zone} зон` : "Зон тодорхойгүй"}</h3>
                      <ul>{g.rows.filter((m) => m.zone === zone).map((m) => <MatchRow key={m.id} match={m} actions={actions(m)} />)}</ul>
                    </div>
                  ))
                ) : <ul className="divide-y">{g.rows.map((m) => <MatchRow key={m.id} match={m} actions={actions(m)} />)}</ul>}
              </section>
            ))}

      <FormDrawer
        open={editInfo && !!info.data}
        onClose={() => setEditInfo(false)}
        onSaved={info.reload}
        title={`${sportName(kind)} ${year}`}
        description="Тэмцээний мэдээлэл"
        fields={infoFields}
        initial={{ ...info.data }}
        onSubmit={(body) => api(`${base}/info?year=${year}`, { method: "PUT", body })}
      />
      <FormDrawer
        open={!!editing}
        onClose={() => setEditing(null)}
        onSaved={matches.reload}
        title={current ? "Тоглолт засах" : "Тоглолт нэмэх"}
        description={`${sportName(kind)} · ${year} он`}
        fields={matchFields}
        initial={current ? { ...current } : { stage: stage || "zones", zone: "A", scoreA: 0, scoreB: 0 }}
        onSubmit={(body) => (current ? api(`${base}/matches/${current.id}`, { method: "PUT", body }) : api(`${base}/matches?year=${year}`, { method: "POST", body }))}
      />
    </>
  );
}
