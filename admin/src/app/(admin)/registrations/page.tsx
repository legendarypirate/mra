"use client";

// adminRegistrations() from the reference HTML
import { useState } from "react";
import { Icon } from "@/components/icon";
import { AdminPanel, RegTable } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { exportRegistrations } from "@/lib/exports";
import { useFetchAll } from "@/lib/hooks";
import type { Registration } from "@/lib/types";

const FILTERS: [string, string][] = [["all", "Бүгд"], ["pending", "Хүлээгдэж буй"], ["approved", "Батлагдсан"], ["rejected", "Татгалзсан"]];

export default function RegistrationsPage() {
  const [filter, setFilter] = useState("all");
  const regs = useFetchAll<Registration>("/registrations");

  return (
    <AdminPanel title="Баг, төлөөлөгчдийн бүртгэл">
      <Loaded states={[regs]}>
        {() => {
          const all = regs.data!;
          const list = all.filter((r) => filter === "all" || r.status === filter);
          return (
            <>
              <div className="admin-filter">
                <div className="admin-pills">
                  {FILTERS.map(([id, name]) => (
                    <button key={id} type="button" className={filter === id ? "selected" : ""} onClick={() => setFilter(id)}>
                      {name} ({id === "all" ? all.length : all.filter((r) => r.status === id).length})
                    </button>
                  ))}
                </div>
                <button className="btn soft small" type="button" onClick={exportRegistrations}><Icon name="download" size={14} /> CSV</button>
              </div>
              <div style={{ overflow: "auto" }}>{list.length ? <RegTable list={list} /> : <div className="empty">Энэ төлөвт бүртгэл байхгүй.</div>}</div>
            </>
          );
        }}
      </Loaded>
    </AdminPanel>
  );
}
