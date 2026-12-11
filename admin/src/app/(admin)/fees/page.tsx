"use client";

// adminFees() from the reference HTML
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { exportFees } from "@/lib/exports";
import { useFetchAll } from "@/lib/hooks";
import { badgeClass, FEE_YEARS, feeLabel, money, nextDueText } from "@/lib/mra";
import type { Due } from "@/lib/types";

export default function FeesPage() {
  const { feeYear, setFeeYear, openModal } = useAdminState();
  // One row per company for the year (companies without a record come back as 'unset')
  const year = useFetchAll<Due>(`/dues?year=${feeYear}`);
  // Every year's records, for «Дараагийн тов»
  const all = useFetchAll<Due>("/dues");

  return (
    <AdminPanel title={`Гишүүний жилийн татвар · ${feeYear}`}>
      <div className="admin-help" style={{ marginBottom: 14 }}>
        <strong>Нэгдсэн жилийн хураамж: 2,500,000 ₮</strong> · Бүх гишүүн компанид ижил. Төлбөрийн төлөв, төлсөн огноог засна. Дараагийн хугацаа төлсөн өдрөөс 1 жилийн дараа автоматаар гарна.
      </div>
      <div className="admin-filter">
        <div className="admin-pills">
          {FEE_YEARS.map((y) => <button key={y} type="button" className={feeYear === y ? "selected" : ""} onClick={() => setFeeYear(y)}>{y}</button>)}
        </div>
        <button className="btn soft small" type="button" onClick={() => exportFees(feeYear)}><Icon name="download" size={14} /> CSV</button>
      </div>
      <Loaded states={[year, all]}>
        {() => {
          const list = year.data!;
          const sum = list.reduce((s, d) => s + Number(d.amount || 0), 0);
          const paid = list.filter((d) => d.status === "paid");
          const paidSum = paid.reduce((s, d) => s + Number(d.amount || 0), 0);
          const byCompany = (id: number) => all.data!.filter((d) => d.companyId === id);
          return (
            <>
              <div className="admin-finance-stats">
                <div><small>Нийт ногдуулсан</small><strong>{money(sum)}</strong></div>
                <div><small>Баталгаажсан</small><strong>{money(paidSum)}</strong></div>
                <div><small>Төлсөн байгууллага</small><strong>{paid.length}</strong></div>
              </div>
              <div style={{ overflow: "auto" }}>
                <table className="data-table">
                  <thead><tr><th>Компани</th><th>Татвар</th><th>Төлөв</th><th>Төлсөн өдөр</th><th>Дараагийн тов</th><th>Үйлдэл</th></tr></thead>
                  <tbody>
                    {list.map((d) => (
                      <tr key={d.companyId}>
                        <td><b>{d.company?.name}</b></td>
                        <td>{money(d.amount)}</td>
                        <td><span className={`pill ${badgeClass(d.status)}`}>{feeLabel(d.status)}</span></td>
                        <td>{d.paidDate || "—"}</td>
                        <td>{nextDueText(byCompany(d.companyId))}</td>
                        <td>
                          <button className="btn soft small" type="button" onClick={() => openModal({ type: "duesForm", companyId: d.companyId, companyName: d.company?.name ?? "" })}>
                            <Icon name="edit" size={13} /> Засах
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </>
          );
        }}
      </Loaded>
    </AdminPanel>
  );
}
