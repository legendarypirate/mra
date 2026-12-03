"use client";

import { useState } from "react";
import Link from "next/link";
import { useParams } from "next/navigation";
import { ArrowLeft, KeyRound, Pencil, Plus } from "lucide-react";
import { DataTable } from "@/components/data-table";
import { DueDrawer } from "@/components/due-drawer";
import { PageHeader } from "@/components/page-header";
import { EditButton } from "@/components/row-actions";
import { ErrorState } from "@/components/states";
import { ActiveBadge, FeeBadge } from "@/components/status-badge";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { useFetch } from "@/lib/hooks";
import { money } from "@/lib/labels";
import type { Company, Due } from "@/lib/types";
import { CompanyDrawer, PasswordDrawer } from "../company-drawers";

export default function CompanyPage() {
  const { id } = useParams<{ id: string }>();
  const { data: company, error, reload } = useFetch<Company>(`/companies/${id}`);
  const [editing, setEditing] = useState(false);
  const [resetting, setResetting] = useState(false);
  const [due, setDue] = useState<Due | "new" | null>(null);

  const back = <Link href="/companies" className="mb-3 inline-flex items-center gap-1 text-sm text-muted-foreground hover:text-foreground"><ArrowLeft className="size-4" />Гишүүн компаниуд</Link>;
  if (error) return <>{back}<ErrorState message={error} retry={reload} /></>;
  if (!company) return <>{back}<Skeleton className="mb-5 h-8 w-64" /><Skeleton className="mb-6 h-28" /><Skeleton className="h-48" /></>;

  const info: [string, React.ReactNode][] = [
    ["HR нэвтрэх нэр", company.username],
    ["Холбоо барих", company.contact || "—"],
    ["И-мэйл", company.email || "—"],
    ["Төлөв", <ActiveBadge key="a" active={company.active} />],
  ];

  return (
    <>
      {back}
      <PageHeader title={company.name}>
        <Button variant="outline" size="lg" onClick={() => setResetting(true)}><KeyRound />Нууц үг солих</Button>
        <Button size="lg" onClick={() => setEditing(true)}><Pencil />Засах</Button>
      </PageHeader>
      <dl className="mb-8 grid gap-4 rounded-xl border bg-card p-4 sm:grid-cols-2 lg:grid-cols-4">
        {info.map(([label, value]) => (
          <div key={label} className="min-w-0">
            <dt className="text-sm text-muted-foreground">{label}</dt>
            <dd className="mt-1 font-medium break-words">{value}</dd>
          </div>
        ))}
      </dl>
      <div className="mb-3 flex items-center justify-between gap-2">
        <h2 className="text-lg font-semibold">Гишүүнчлэлийн татвар</h2>
        <Button variant="outline" size="lg" onClick={() => setDue("new")}><Plus />Татвар нэмэх</Button>
      </div>
      <DataTable
        rows={company.dues}
        loading={false}
        reload={reload}
        rowKey={(d) => d.year}
        empty="Татварын мэдээлэл алга."
        columns={[
          { header: "Он", cell: (d) => <span className="font-medium">{d.year}</span> },
          { header: "Дүн", cell: (d) => money(d.amount) },
          { header: "Төлөв", cell: (d) => <FeeBadge status={d.status} /> },
          { header: "Төлөх хугацаа", cell: (d) => d.dueDate || "—" },
          { header: "Төлсөн огноо", cell: (d) => d.paidDate || "—" },
          { header: "Баримт", cell: (d) => d.reference || "—" },
        ]}
        actions={(d) => <EditButton onClick={() => setDue(d)} />}
      />
      <CompanyDrawer company={editing ? company : null} onClose={() => setEditing(false)} onSaved={reload} />
      <PasswordDrawer company={resetting ? company : null} onClose={() => setResetting(false)} />
      <DueDrawer due={due} companyId={company.id} companyName={company.name} usedYears={company.dues?.map((d) => d.year)} onClose={() => setDue(null)} onSaved={reload} />
    </>
  );
}
