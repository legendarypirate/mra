"use client";

// adminNotices() from the reference HTML
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { api } from "@/lib/api";
import { run, useFetchAll } from "@/lib/hooks";
import type { Notice } from "@/lib/types";

export default function NoticesPage() {
  const { openModal } = useAdminState();
  const notices = useFetchAll<Notice>("/notices");

  const remove = (n: Notice) => {
    if (!confirm("Мэдэгдлийг устгах уу?")) return;
    run(() => api(`/notices/${n.id}`, { method: "DELETE" }));
  };

  return (
    <AdminPanel title="Мэдээ, мэдэгдлийн удирдлага">
      <div className="flex-line" style={{ marginBottom: 15 }}>
        <span className="small-text">Нийтэд болон гишүүнд зориулсан мэдээлэл</span>
        <button className="btn gold small" type="button" onClick={() => openModal({ type: "noticeForm" })}><Icon name="plus" size={14} /> Шинэ зар</button>
      </div>
      <Loaded states={[notices]}>
        {() => notices.data!.map((n) => (
          <div className="admin-notice" key={n.id}>
            <div>
              <div className="admin-notice-title">{n.title}</div>
              <p>{n.body}</p>
              <span className={`pill ${n.audience === "public" ? "blue" : "amber"}`}>{n.audience === "public" ? "Нийтэд" : "Гишүүдэд"}</span>{" "}
              <span className="small-text">{n.date}</span>
            </div>
            <div className="actions">
              <button className="btn soft small" type="button" onClick={() => openModal({ type: "noticeForm", notice: n })}><Icon name="edit" size={13} /> Засах</button>
              <button className="btn danger small" type="button" aria-label="Устгах" onClick={() => remove(n)}><Icon name="trash" size={13} /></button>
            </div>
          </div>
        ))}
      </Loaded>
    </AdminPanel>
  );
}
