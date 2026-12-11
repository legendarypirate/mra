"use client";

// adminCompanies() from the reference HTML
import { useState } from "react";
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { Loaded } from "@/components/states";
import { api } from "@/lib/api";
import { exportCompanies } from "@/lib/exports";
import { run, useFetchAll } from "@/lib/hooks";
import { badgeClass, feeLabel, money } from "@/lib/mra";
import type { Company, Due } from "@/lib/types";

export default function CompaniesPage() {
  const { feeYear, openModal } = useAdminState();
  const [search, setSearch] = useState("");
  const companies = useFetchAll<Company>("/companies");
  const dues = useFetchAll<Due>(`/dues?year=${feeYear}`);

  const remove = (c: Company) => {
    if (!confirm(c.name + " байгууллагыг устгах уу?")) return;
    // The server refuses a company with registrations or dues history and says why
    run(() => api(`/companies/${c.id}`, { method: "DELETE" }), "Компани устгагдлаа");
  };

  return (
    <AdminPanel title="Компани / HR нэвтрэх эрх">
      <div className="admin-filter">
        <input id="adminCompanySearch" placeholder="Компанийн нэр, HR нэрээр хайх..." value={search} onChange={(e) => setSearch(e.target.value)} />
        <button className="btn gold small" type="button" onClick={() => openModal({ type: "companyForm" })}><Icon name="plus" size={14} /> Компани нэмэх</button>
        <button className="btn soft small" type="button" onClick={exportCompanies}><Icon name="download" size={14} /> CSV</button>
      </div>
      <Loaded states={[companies, dues]}>
        {() => {
          const q = search.toLowerCase();
          const list = companies.data!.filter((c) => c.name.toLowerCase().includes(q) || c.username.toLowerCase().includes(q));
          const fee = (id: number) => dues.data!.find((d) => d.companyId === id);
          return (
            <div style={{ overflow: "auto" }}>
              <table className="data-table">
                <thead><tr><th>Байгууллага</th><th>HR нэвтрэх нэр</th><th>{feeYear} оны татвар</th><th>Төлөв</th><th>Удирдлага</th></tr></thead>
                <tbody>
                  {list.map((c) => {
                    const f = fee(c.id);
                    const status = f?.status ?? "unset";
                    return (
                      <tr key={c.id}>
                        <td><b>{c.name}</b><div className="small-text">ID: {c.id}</div></td>
                        <td>{c.username}</td>
                        <td>{money(f?.amount ?? 0)}</td>
                        <td><span className={`pill ${badgeClass(status)}`}>{feeLabel(status)}</span></td>
                        <td>
                          <div className="actions">
                            <button className="btn soft small" type="button" onClick={() => openModal({ type: "companyForm", company: c })}>HR засах</button>
                            <button className="btn soft small" type="button" onClick={() => openModal({ type: "duesForm", companyId: c.id, companyName: c.name })}>Татвар</button>
                            <button className="btn danger small" type="button" onClick={() => remove(c)}>Устгах</button>
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          );
        }}
      </Loaded>
    </AdminPanel>
  );
}
