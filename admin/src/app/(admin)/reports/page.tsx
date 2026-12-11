"use client";

// adminReports() from the reference HTML
import { useRef, useState } from "react";
import { useAdminState } from "@/components/admin-context";
import { Icon } from "@/components/icon";
import { AdminPanel } from "@/components/reg-table";
import { api } from "@/lib/api";
import { exportBackup, exportCompanies, exportFees, exportRegistrations } from "@/lib/exports";
import { run } from "@/lib/hooks";
import { toast } from "@/lib/toast";

const BACKUP_TABLES = ["companies", "events", "notices", "sportInfos", "dues", "registrations", "sportMatches"];

export default function ReportsPage() {
  const { feeYear } = useAdminState();
  const file = useRef<HTMLInputElement>(null);
  const [busy, setBusy] = useState(false);

  async function restore() {
    const f = file.current?.files?.[0];
    if (!f) return toast("JSON файл сонгоно уу");
    let next: { format?: string; data?: Record<string, unknown> };
    try {
      next = JSON.parse(await f.text());
      if (next?.format !== "mra-connect-backup" || !next.data || BACKUP_TABLES.some((t) => !Array.isArray(next.data![t]))) throw new Error("Format");
    } catch {
      return toast("JSON бүтэц тохирохгүй байна");
    }
    if (!confirm("Одоогийн демо мэдээллийг нөөц дэх өгөгдлөөр солих уу?")) return;
    setBusy(true);
    const ok = await run(() => api("/backup/import", { method: "POST", body: next }), "Нөөц сэргээгдлээ");
    setBusy(false);
    if (ok && file.current) file.current.value = "";
  }

  return (
    <>
      <AdminPanel title="Өгөгдөл / тайлан">
        <p className="small-text">Бүртгэл, байгууллага, татварын мэдээллийг CSV-ээр татах, демо сангаа JSON хэлбэрээр нөөцлөх боломжтой.</p>
        <div className="admin-report-grid">
          <button type="button" onClick={exportRegistrations}><Icon name="users" size={25} /><b>Бүртгэлийн тайлан</b><span>CSV татах</span></button>
          <button type="button" onClick={exportCompanies}><Icon name="building" size={25} /><b>Байгууллагын тайлан</b><span>CSV татах</span></button>
          <button type="button" onClick={() => exportFees(feeYear)}><Icon name="credit" size={25} /><b>Жилийн татварын тайлан</b><span>CSV татах</span></button>
          <button type="button" onClick={exportBackup}><Icon name="download" size={25} /><b>Мэдээллийн нөөц</b><span>JSON архив</span></button>
        </div>
      </AdminPanel>
      <AdminPanel title="Нөөцөөс сэргээх">
        <p className="small-text">Демо орчны JSON нөөцийг ачаалж бүх бүртгэл, компани, арга хэмжээг сэргээнэ. Нөөцгүй бол өмнөх өгөгдөл буцаагдахгүй.</p>
        <div className="admin-restore">
          <input type="file" id="adminBackupFile" ref={file} accept="application/json,.json" />
          <button className="btn soft" type="button" disabled={busy} onClick={restore}>Нөөц сэргээх</button>
        </div>
        {/* The HTML's «Демо өгөгдлийг анхны байдалд оруулах» button is left out: the server has no reset, by design. */}
      </AdminPanel>
    </>
  );
}
