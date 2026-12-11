"use client";

// adminOverview() + adminStats() from the reference HTML
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import type { IconName } from "@/components/icon-sprite";
import { AdminPanel, RegTable } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { api } from "@/lib/api";
import { useFetch, useLoad } from "@/lib/hooks";
import { badgeClass, money, sportTypes, statusName } from "@/lib/mra";
import type { Dashboard, Page, Registration, SportInfo } from "@/lib/types";

export default function DashboardPage() {
  const { feeYear, openModal } = useAdminState();
  const router = useRouter();
  const dash = useFetch<Dashboard>(`/dashboard?year=${feeYear}`);
  const pending = useFetch<Page<Registration>>("/registrations?status=pending&limit=8");
  const infos = useLoad<SportInfo[]>("sport-infos", () => Promise.all(sportTypes.map((t) => api<SportInfo>(`/sports/${t.id}/info`))));

  return (
    <Loaded states={[dash, pending, infos]}>
      {() => {
        const d = dash.data!;
        const tiles: [string, number, string, IconName][] = [
          ["Гишүүн байгууллага", d.companies, "Компани / HR", "building"],
          ["Арга хэмжээ", d.events, "Нийт event", "calendar"],
          ["Шийдэх бүртгэл", d.pendingRegistrations, "Админ батална", "users"],
          ["Төлсөн гишүүн", d.paidCount, `${feeYear} он`, "credit"],
        ];
        return (
          <>
            <div className="admin-stats">
              {tiles.map((x) => (
                <div className="admin-stat" key={x[0]}>
                  <div className="admin-stat-upper"><span className="admin-stat-icon"><Icon name={x[3]} size={18} /></span><span className="small">{x[2]}</span></div>
                  <strong>{x[1]}</strong>
                  <div className="small">{x[0]}</div>
                </div>
              ))}
            </div>
            <div className="admin-two-cols">
              <AdminPanel title="Шуурхай үйлдлүүд">
                <div className="admin-quick-actions">
                  <button type="button" onClick={() => openModal({ type: "eventForm" })}><Icon name="calendar" size={21} /><b>Event үүсгэх</b><small>Тэмцээн, сургалт, аялал</small></button>
                  <button type="button" onClick={() => openModal({ type: "companyForm" })}><Icon name="building" size={21} /><b>HR эрх нээх</b><small>Компани бүртгэх</small></button>
                  <button type="button" onClick={() => openModal({ type: "noticeForm" })}><Icon name="bell" size={21} /><b>Мэдэгдэл</b><small>Гишүүдэд мэдээлэх</small></button>
                  <button type="button" onClick={() => router.push("/fees")}><Icon name="credit" size={21} /><b>Жилийн татвар</b><small>Төлөв, хугацаа удирдах</small></button>
                </div>
              </AdminPanel>
              <AdminPanel title="2026 спортын хөтөлбөр">
                <div className="admin-home-sports">
                  {sportTypes.map((t, i) => {
                    const s = infos.data![i].status;
                    return <div key={t.id}><span>{t.emoji} {t.name}</span><b className={`pill ${badgeClass(s)}`}>{statusName(s)}</b></div>;
                  })}
                </div>
                <Link href="/sports" className="btn soft wide">Спорт удирдах <Icon name="chevron" size={15} /></Link>
              </AdminPanel>
            </div>
            <AdminPanel title="Баталгаажуулах бүртгэлүүд">
              {pending.data!.items.length
                ? <div style={{ overflow: "auto" }}><RegTable list={pending.data!.items} /></div>
                : <div className="empty">Одоогоор шийдвэр хүлээсэн бүртгэл алга.</div>}
            </AdminPanel>
            <AdminPanel title={`${feeYear} оны төлөгдөөгүй гишүүд`}>
              {d.unpaid.length ? (
                <div className="admin-mini-company-list">
                  {d.unpaid.slice(0, 8).map((c) => (
                    <button key={c.companyId} type="button" onClick={() => openModal({ type: "duesForm", companyId: c.companyId, companyName: c.name })}>
                      <b>{c.name}</b><small>{money(c.amount)}</small><Icon name="chevron" size={15} />
                    </button>
                  ))}
                </div>
              ) : <div className="empty">Төлөгдөөгүй татвартай компани алга.</div>}
            </AdminPanel>
          </>
        );
      }}
    </Loaded>
  );
}
