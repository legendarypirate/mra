"use client";

// adminEventTable() from the reference HTML
import { useState } from "react";
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { api } from "@/lib/api";
import { run, useFetchAll } from "@/lib/hooks";
import { badgeClass, catName, statusName } from "@/lib/mra";
import type { MraEvent, Registration } from "@/lib/types";

export default function EventsPage() {
  const { openModal } = useAdminState();
  const [search, setSearch] = useState("");
  const events = useFetchAll<MraEvent>("/events");
  const regs = useFetchAll<Registration>("/registrations");

  const remove = (e: MraEvent) => {
    if (!confirm("Энэ арга хэмжээг устгах уу? Бүртгэлтэй арга хэмжээг устгах боломжгүй.")) return;
    run(() => api(`/events/${e.id}`, { method: "DELETE" }), "Арга хэмжээ устгагдлаа");
  };

  return (
    <AdminPanel title="Арга хэмжээний удирдлага">
      <div className="admin-filter">
        <input id="adminEventSearch" placeholder="Арга хэмжээ хайх" value={search} onChange={(e) => setSearch(e.target.value)} />
        <button className="btn gold small" type="button" onClick={() => openModal({ type: "eventForm" })}><Icon name="plus" size={15} /> Шинэ event</button>
      </div>
      <Loaded states={[events, regs]}>
        {() => {
          const q = search.toLowerCase();
          const list = events.data!.filter((e) => !search || `${e.title} ${e.date}`.toLowerCase().includes(q));
          return (
            <div style={{ overflow: "auto" }}>
              <table className="data-table">
                <thead><tr><th>Арга хэмжээ</th><th>Ангилал</th><th>Хугацаа</th><th>Төлөв</th><th>Бүртгэл</th><th>Үйлдэл</th></tr></thead>
                <tbody>
                  {list.length ? list.map((e) => (
                    <tr key={e.id}>
                      <td><b>{e.title}</b></td>
                      <td>{catName(e.category)}</td>
                      <td>{e.date}</td>
                      <td><span className={`pill ${badgeClass(e.status)}`}>{statusName(e.status)}</span></td>
                      <td>{regs.data!.filter((r) => r.eventId === e.id).length}</td>
                      <td>
                        <div className="actions">
                          <button className="btn soft small" type="button" onClick={() => openModal({ type: "eventForm", event: e })}><Icon name="edit" size={13} /> Засах</button>
                          <button className="btn danger small" type="button" aria-label="Устгах" onClick={() => remove(e)}><Icon name="trash" size={13} /></button>
                        </div>
                      </td>
                    </tr>
                  )) : (
                    <tr><td colSpan={6} style={{ textAlign: "center", color: "#8391a2", padding: 32 }}>Арга хэмжээ бүртгэгдээгүй. «Шинэ event» дарж нийтлээрэй.</td></tr>
                  )}
                </tbody>
              </table>
            </div>
          );
        }}
      </Loaded>
    </AdminPanel>
  );
}
