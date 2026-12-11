"use client";

// regTable() from the reference HTML
import { badgeClass, sportById, statusName } from "@/lib/mra";
import type { Registration } from "@/lib/types";
import { useAdminState } from "./admin-context";
import { approveRegistration } from "./modals";

export function RegTable({ list }: { list: Registration[] }) {
  const { openModal } = useAdminState();
  return (
    <table className="data-table">
      <thead><tr><th>Арга хэмжээ</th><th>Байгууллага</th><th>Баг / төлөөлөгч</th><th>Хүмүүс</th><th>Төлөв</th><th>Үйлдэл</th></tr></thead>
      <tbody>
        {list.map((r) => (
          <tr key={r.id}>
            <td>{r.event?.title || "Устгасан"}<div className="small-text">{sportById(r.sportKind)?.name || r.gender || ""}</div></td>
            <td>{r.company?.name ?? ""}</td>
            <td><b>{r.teamName}</b><small className="admin-muted-block">{r.captain} · {r.phone}</small></td>
            <td>{r.players.length}</td>
            <td><span className={`pill ${badgeClass(r.status)}`}>{statusName(r.status)}</span></td>
            <td>
              <div className="actions">
                <button className="btn soft small" type="button" onClick={() => openModal({ type: "registrationDetail", reg: r })}>Дэлгэрэнгүй</button>
                <button className="btn soft small" type="button" aria-label="Батлах" onClick={() => approveRegistration(r.id)}>✓</button>
                <button className="btn danger small" type="button" aria-label="Татгалзах" onClick={() => openModal({ type: "rejectForm", reg: r })}>✕</button>
              </div>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export function AdminPanel({ title, children }: { title: React.ReactNode; children: React.ReactNode }) {
  return <div className="admin-panel"><h3>{title}</h3>{children}</div>;
}
