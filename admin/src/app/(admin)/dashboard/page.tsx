"use client";

import { useState } from "react";
import Link from "next/link";
import { Building2, CalendarCheck, Check, ClipboardList, Receipt, Wallet, X, type LucideIcon } from "lucide-react";
import { ApproveDueDialog } from "@/components/approve-due-dialog";
import { useConfirm } from "@/components/confirm";
import { PageHeader } from "@/components/page-header";
import { RejectDrawer } from "@/components/reject-drawer";
import { EmptyState, ErrorState } from "@/components/states";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { api } from "@/lib/api";
import { run, useFetch } from "@/lib/hooks";
import { dateTime, money, moneyTotal, sportName } from "@/lib/labels";
import type { Dashboard, Due, Page, Registration } from "@/lib/types";

function Stat({ label, value, icon: Icon, href }: { label: string; value?: string | number; icon: LucideIcon; href: string }) {
  return (
    <Link href={href} className="rounded-xl border bg-card p-4 transition-colors outline-none hover:border-ring focus-visible:ring-2 focus-visible:ring-ring">
      <span className="mb-3 flex size-9 items-center justify-center rounded-lg bg-secondary text-secondary-foreground"><Icon className="size-4.5" /></span>
      {value === undefined ? <Skeleton className="h-8 w-20" /> : <p className="text-2xl font-bold tracking-tight">{value}</p>}
      <p className="mt-1 text-sm text-muted-foreground">{label}</p>
    </Link>
  );
}

function Panel<T>({ title, href, list, empty, children }: {
  title: string; href: string; list: ReturnType<typeof useFetch<Page<T>>>; empty: string; children: (item: T) => React.ReactNode;
}) {
  return (
    <section className="rounded-xl border bg-card">
      <div className="flex items-center justify-between gap-2 border-b px-4 py-3">
        <h2 className="font-semibold">{title}</h2>
        <Link href={href} className="text-sm text-muted-foreground underline-offset-4 hover:underline">Бүгдийг харах</Link>
      </div>
      {list.error ? <ErrorState message={list.error} retry={list.reload} />
        : list.loading || !list.data ? <div className="space-y-3 p-4">{[0, 1, 2].map((i) => <Skeleton key={i} className="h-12" />)}</div>
          : !list.data.items.length ? <EmptyState title={empty} />
            : <ul className="divide-y">{list.data.items.map(children)}</ul>}
    </section>
  );
}

export default function DashboardPage() {
  const stats = useFetch<Dashboard>("/dashboard");
  const regs = useFetch<Page<Registration>>("/registrations?status=pending&limit=5");
  const receipts = useFetch<Page<Due>>("/dues?status=pending&limit=5");
  const [rejecting, setRejecting] = useState<Registration | null>(null);
  const [approvingDue, setApprovingDue] = useState<Due | null>(null);
  const [busy, setBusy] = useState("");
  const confirm = useConfirm();

  const reload = () => {
    stats.reload();
    regs.reload();
    receipts.reload();
  };

  async function act(key: string, path: string, message: string) {
    setBusy(key);
    await run(() => api(path, { method: "POST" }), message);
    setBusy("");
    reload();
  }

  async function approveReg(r: Registration) {
    const what = [r.sportKind ? sportName(r.sportKind) : r.event.title, r.teamName].filter(Boolean).join(" · ");
    if (await confirm({ title: "Бүртгэл батлах уу?", description: `${r.company.name} · ${what}`, action: "Батлах", destructive: false })) {
      await act(`r${r.id}`, `/registrations/${r.id}/approve`, "Бүртгэл батлагдлаа.");
    }
  }

  async function rejectDue(d: Due) {
    if (await confirm({ title: "Баримтаас татгалзах уу?", description: `${d.company?.name} · ${d.year} он. Төлөв «Төлөөгүй» болно.`, action: "Татгалзах" })) {
      await act(`d${d.id}`, `/dues/${d.id}/reject`, "Баримтаас татгалзлаа.");
    }
  }

  const s = stats.data;
  return (
    <>
      <PageHeader title="Хянах самбар" />
      {stats.error ? (
        <div className="mb-6 rounded-xl border bg-card"><ErrorState message={stats.error} retry={stats.reload} /></div>
      ) : (
        <div className="mb-6 grid grid-cols-2 gap-3 lg:grid-cols-5">
          <Stat label="Гишүүн компани" value={s?.companies} icon={Building2} href="/companies" />
          <Stat label="Нээлттэй арга хэмжээ" value={s?.openEvents} icon={CalendarCheck} href="/events" />
          <Stat label="Хүлээгдэж буй бүртгэл" value={s?.pendingRegistrations} icon={ClipboardList} href="/registrations?status=pending" />
          <Stat label="Шалгах төлбөр" value={s?.pendingReceipts} icon={Receipt} href="/dues?year=all&status=pending" />
          <div className="col-span-2 grid lg:col-span-1">
            <Stat label={`${s?.year ?? ""} оны татвар цугларсан`} value={s && moneyTotal(s.duesCollected)} icon={Wallet} href={`/dues?year=${s?.year ?? ""}&status=paid`} />
          </div>
        </div>
      )}
      <div className="grid gap-6 xl:grid-cols-2">
        <Panel<Registration> title="Хүлээгдэж буй бүртгэл" href="/registrations?status=pending" list={regs} empty="Хүлээгдэж буй бүртгэл алга.">
          {(r) => (
            <li key={r.id} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
              <div className="min-w-0 flex-1 basis-48">
                <p className="font-medium">{r.company.name}</p>
                <p className="text-sm text-muted-foreground">{[r.sportKind ? sportName(r.sportKind) : r.event.title, r.teamName].filter(Boolean).join(" · ")}</p>
                <p className="text-xs text-muted-foreground">{dateTime(r.createdAt)}</p>
              </div>
              <div className="flex gap-2">
                <Button variant="outline" disabled={busy === `r${r.id}`} onClick={() => approveReg(r)}><Check className="text-tag-green" />Батлах</Button>
                <Button variant="ghost" size="icon" aria-label="Татгалзах" title="Татгалзах" onClick={() => setRejecting(r)}><X className="text-destructive" /></Button>
              </div>
            </li>
          )}
        </Panel>
        <Panel<Due> title="Шалгах төлбөр" href="/dues?year=all&status=pending" list={receipts} empty="Шалгах төлбөрийн баримт алга.">
          {(d) => (
            <li key={d.id} className="flex flex-wrap items-center justify-between gap-3 px-4 py-3">
              <div className="min-w-0 flex-1 basis-48">
                <p className="font-medium">{d.company?.name}</p>
                <p className="text-sm text-muted-foreground">{d.year} он · {money(d.amount)}</p>
                <p className="text-xs break-words text-muted-foreground">Баримт: {d.reference || "—"} · Төлсөн: {d.paidDate || "—"}</p>
              </div>
              <div className="flex gap-2">
                <Button variant="outline" disabled={busy === `d${d.id}`} onClick={() => setApprovingDue(d)}><Check className="text-tag-green" />Батлах</Button>
                <Button variant="ghost" size="icon" aria-label="Татгалзах" title="Татгалзах" onClick={() => rejectDue(d)}><X className="text-destructive" /></Button>
              </div>
            </li>
          )}
        </Panel>
      </div>
      <ApproveDueDialog due={approvingDue} onClose={() => setApprovingDue(null)} onDone={reload} />
      <RejectDrawer reg={rejecting} onClose={() => setRejecting(null)} onSaved={reload} />
    </>
  );
}
