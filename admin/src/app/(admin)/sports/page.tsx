"use client";

// adminSports() from the reference HTML
import { useState } from "react";
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { api } from "@/lib/api";
import { run, useFetch, useFetchAll, useLoad } from "@/lib/hooks";
import { badgeClass, sportById, sportTypes, stageShort, statusName } from "@/lib/mra";
import type { Registration, SportInfo, SportKind, SportMatch } from "@/lib/types";

export default function SportsPage() {
  const { openModal } = useAdminState();
  const [kind, setKind] = useState<SportKind>("basketball");
  const t = sportById(kind)!;
  const infos = useLoad<SportInfo[]>("sport-infos", () => Promise.all(sportTypes.map((x) => api<SportInfo>(`/sports/${x.id}/info`))));
  const regs = useFetchAll<Registration>("/registrations");
  const matches = useFetch<{ items: SportMatch[] }>(`/sports/${kind}/matches`);

  const removeMatch = (m: SportMatch) => {
    if (!confirm("Тоглолтыг устгах уу?")) return;
    run(() => api(`/sports/${kind}/matches/${m.id}`, { method: "DELETE" }));
  };

  return (
    <Loaded states={[infos, regs]}>
      {() => {
        // Season year: what the server answers for info without ?year=
        const season = infos.data![0].year;
        const seasonRegs = regs.data!.filter((r) => r.sportYear === season);
        const approved = seasonRegs.filter((r) => r.sportKind === t.id && r.status === "approved");
        return (
          <>
            <AdminPanel title={`${season} оны спортын төрлүүд`}>
              <div className="admin-sports-grid">
                {sportTypes.map((x, i) => {
                  const s = infos.data![i];
                  const n = seasonRegs.filter((r) => r.sportKind === x.id);
                  return (
                    <div className="admin-sport-tile" key={x.id}>
                      <div className="flex-line"><h3>{x.emoji} {x.name}</h3><span className={`pill ${badgeClass(s.status)}`}>{statusName(s.status)}</span></div>
                      <div className="small-text">{s.date} · {s.venue}</div>
                      <div className="admin-tile-count"><strong>{n.length}</strong> багийн бүртгэл <b>{n.filter((r) => r.status === "approved").length} батлагдсан</b></div>
                      <button className="btn soft small" type="button" onClick={() => openModal({ type: "sportSettings", kind: x.id, info: s })}><Icon name="edit" size={14} /> Тов / төлөв засах</button>
                      <button className="btn ghost small" type="button" onClick={() => setKind(x.id)}>Тоглолтууд <Icon name="chevron" size={14} /></button>
                    </div>
                  );
                })}
              </div>
            </AdminPanel>
            <AdminPanel title={`Зон, оноо, bracket — ${t.name}`}>
              <div className="flex-line admin-section-actions">
                <div>
                  <span className="small-text">{approved.length} батлагдсан баг · {matches.data?.items.length ?? 0} тоглолт</span>
                  <p className="small-text">Тоглолтын оноог оруулахад апп дээрх 2026 оны хэсэгт шууд харагдана.</p>
                </div>
                <button className="btn gold small" type="button" disabled={approved.length < 2} onClick={() => openModal({ type: "matchForm", kind: t.id })}><Icon name="plus" size={14} /> Тоглолт нэмэх</button>
              </div>
              <div className="admin-filter">
                {sportTypes.map((x) => (
                  <button key={x.id} type="button" className={`btn ${x.id === t.id ? "gold" : "soft"} small`} onClick={() => setKind(x.id)}>{x.emoji} {x.name}</button>
                ))}
              </div>
              {approved.length < 2 && <div className="admin-help">Эхлээд HR-аас ирсэн 2 буюу түүнээс олон багийн бүртгэлийг батална. Дараа нь тоглолт нэмнэ.</div>}
              <Loaded states={[matches]}>
                {() => (
                  <div style={{ overflow: "auto" }}>
                    <table className="data-table">
                      <thead><tr><th>Шат / Зон</th><th>А баг</th><th>Оноо</th><th>Б баг</th><th>Огноо</th><th>Үйлдэл</th></tr></thead>
                      <tbody>
                        {matches.data!.items.length ? matches.data!.items.map((m) => (
                          <tr key={m.id}>
                            <td>{stageShort(m.stage)} {m.zone || ""}</td>
                            <td>{m.teamA || "—"}</td>
                            <td><b>{Number(m.scoreA)} : {Number(m.scoreB)}</b></td>
                            <td>{m.teamB || "—"}</td>
                            <td>{m.when || "—"}</td>
                            <td>
                              <div className="actions">
                                <button className="btn soft small" type="button" onClick={() => openModal({ type: "matchForm", kind: t.id, match: m })}>Засах</button>
                                <button className="btn danger small" type="button" onClick={() => removeMatch(m)}>Устгах</button>
                              </div>
                            </td>
                          </tr>
                        )) : <tr><td colSpan={6}>Одоогоор тоглолт оруулаагүй.</td></tr>}
                      </tbody>
                    </table>
                  </div>
                )}
              </Loaded>
            </AdminPanel>
            <AdminPanel title="2025 оны архив">
              <p className="small-text">2025 оны A–D зон болон bracket нь өмнөх аппын туршилтын жишиг өгөгдөл бөгөөд бодит тэмцээний архив биш. 2026 оны шинэ тоглолтуудыг дээрх удирдлагаар оруулна.</p>
            </AdminPanel>
          </>
        );
      }}
    </Loaded>
  );
}
