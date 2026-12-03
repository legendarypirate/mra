"use client";

import { useEffect, type Key, type ReactNode } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { EmptyState, ErrorState } from "@/components/states";
import { cn } from "@/lib/utils";
import type { Page } from "@/lib/types";

export type Column<T> = { header: string; cell: (row: T) => ReactNode; className?: string };

type Props<T> = {
  columns: Column<T>[]; // the first column is the card title on phones
  rows?: T[];
  rowKey: (row: T) => Key;
  loading: boolean;
  error?: string;
  reload: () => void;
  empty: string;
  actions?: (row: T) => ReactNode;
};

export function DataTable<T>({ columns, rows, rowKey, loading, error, reload, empty, actions }: Props<T>) {
  const box = "overflow-hidden rounded-xl border bg-card";
  if (error) return <div className={box}><ErrorState message={error} retry={reload} /></div>;
  if (!loading && rows && !rows.length) return <div className={box}><EmptyState title={empty} /></div>;

  if (loading || !rows) {
    return (
      <div className={cn(box, "divide-y")} aria-busy="true" aria-label="Ачаалж байна">
        {Array.from({ length: 6 }, (_, i) => (
          <div key={i} className="flex gap-4 p-4">
            <Skeleton className="h-5 flex-2" /><Skeleton className="h-5 flex-1" /><Skeleton className="hidden h-5 flex-1 sm:block" />
          </div>
        ))}
      </div>
    );
  }

  const [first, ...rest] = columns;
  return (
    <>
      <div className={cn(box, "hidden md:block")}>
        <Table>
          <TableHeader>
            <TableRow className="bg-muted/60 hover:bg-muted/60">
              {columns.map((c) => <TableHead key={c.header} className={cn("px-4 text-xs text-muted-foreground", c.className)}>{c.header}</TableHead>)}
              {actions && <TableHead className="px-4"><span className="sr-only">Үйлдэл</span></TableHead>}
            </TableRow>
          </TableHeader>
          <TableBody>
            {rows.map((row) => (
              <TableRow key={rowKey(row)}>
                {columns.map((c) => <TableCell key={c.header} className={cn("px-4 py-3 whitespace-normal", c.className)}>{c.cell(row)}</TableCell>)}
                {actions && <TableCell className="px-4 py-2"><div className="flex justify-end gap-1">{actions(row)}</div></TableCell>}
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </div>
      <ul className="space-y-3 md:hidden">
        {rows.map((row) => (
          <li key={rowKey(row)} className="rounded-xl border bg-card p-4 text-sm">
            <div className="mb-3">{first.cell(row)}</div>
            <dl className="space-y-2">
              {rest.map((c) => (
                <div key={c.header} className="flex items-start justify-between gap-4">
                  <dt className="shrink-0 text-muted-foreground">{c.header}</dt>
                  <dd className="min-w-0 text-right break-words">{c.cell(row)}</dd>
                </div>
              ))}
            </dl>
            {actions && <div className="mt-3 flex flex-wrap justify-end gap-1 border-t pt-3">{actions(row)}</div>}
          </li>
        ))}
      </ul>
    </>
  );
}

export function Pagination({ data, onPage }: { data?: Omit<Page<unknown>, "items">; onPage: (page: number) => void }) {
  // The last row of the last page was deleted: step back
  const overflow = data && data.pages > 0 && data.page > data.pages ? data.pages : 0;
  useEffect(() => {
    if (overflow) onPage(overflow);
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [overflow]);

  if (!data || !data.total) return null;
  return (
    <div className="mt-4 flex flex-wrap items-center justify-between gap-2 text-sm text-muted-foreground">
      <span>Нийт {data.total}</span>
      {data.pages > 1 && (
        <div className="flex items-center gap-2">
          <Button variant="outline" size="icon" aria-label="Өмнөх хуудас" disabled={data.page <= 1} onClick={() => onPage(data.page - 1)}><ChevronLeft /></Button>
          <span>{data.page} / {data.pages}</span>
          <Button variant="outline" size="icon" aria-label="Дараагийн хуудас" disabled={data.page >= data.pages} onClick={() => onPage(data.page + 1)}><ChevronRight /></Button>
        </div>
      )}
    </div>
  );
}
