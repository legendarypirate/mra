"use client";

// renderModal() + onSubmit() from the reference HTML, backed by the API.
import { useEffect, useState, type FormEvent, type ReactNode } from "react";
import { api } from "@/lib/api";
import { useFetch, useFetchAll, run } from "@/lib/hooks";
import { ANNUAL_FEE_MNT, nextDueFromPaid, sportById, statusName, validPayDate } from "@/lib/mra";
import { toast } from "@/lib/toast";
import type { Company, Due, Registration, SportInfo, SportKind, SportMatch } from "@/lib/types";
import { useAdminState, type ModalState } from "./admin-context";
import { Icon } from "./icon";
import { ErrorBox, Loading } from "./states";

type Form = Record<string, string>;
const formData = (e: FormEvent<HTMLFormElement>) => Object.fromEntries(new FormData(e.currentTarget)) as Form;

function ModalHeader({ title, subtitle }: { title: string; subtitle: string }) {
  const { closeModal } = useAdminState();
  return (
    <div className="modal-header">
      <div><h2>{title}</h2><p>{subtitle}</p></div>
      <button className="closex" type="button" onClick={closeModal} aria-label="Хаах"><Icon name="close" size={18} /></button>
    </div>
  );
}

function Field({ name, label, value = "", req = false, placeholder = "", type = "text" }: {
  name: string; label: string; value?: string | number; req?: boolean; placeholder?: string; type?: string;
}) {
  return (
    <div className="field">
      <label htmlFor={`f-${name}`}>{label}</label>
      <input id={`f-${name}`} className="input" name={name} type={type} defaultValue={value} placeholder={placeholder} required={req} autoComplete="off" />
    </div>
  );
}

function TextArea({ name, label, value = "", req = false }: { name: string; label: string; value?: string; req?: boolean }) {
  return (
    <div className="field">
      <label htmlFor={`f-${name}`}>{label}</label>
      <textarea id={`f-${name}`} className="textarea" name={name} required={req} defaultValue={value} />
    </div>
  );
}

function OptionsSelect({ name, label, options, value, onChange }: {
  name: string; label: string; options: [string, string][]; value: string; onChange?: (v: string) => void;
}) {
  return (
    <div className="field">
      <label>{label}</label>
      <select className="select" name={name} defaultValue={value} onChange={onChange && ((e) => onChange(e.target.value))}>
        {options.map(([v, l]) => <option key={v} value={v}>{l}</option>)}
      </select>
    </div>
  );
}

// Disables the submit button while the request runs
function useBusy() {
  const [busy, setBusy] = useState(false);
  const wrap = async (fn: () => Promise<unknown>) => {
    if (busy) return;
    setBusy(true);
    try {
      await fn();
    } finally {
      setBusy(false);
    }
  };
  return [busy, wrap] as const;
}

export function Modals({ modal }: { modal: ModalState }) {
  const { closeModal } = useAdminState();

  // openModal(): focus the first input
  useEffect(() => {
    const t = setTimeout(() => document.querySelector<HTMLInputElement>("#modalRoot input:not([type=hidden])")?.focus(), 30);
    return () => clearTimeout(t);
  }, [modal]);

  let body: ReactNode = null;
  switch (modal.type) {
    case "eventForm": body = <EventForm modal={modal} />; break;
    case "companyForm": body = <CompanyForm modal={modal} />; break;
    case "duesForm": body = <DuesForm modal={modal} />; break;
    case "noticeForm": body = <NoticeForm modal={modal} />; break;
    case "sportSettings": body = <SportSettingsForm modal={modal} />; break;
    case "matchForm": body = <MatchForm modal={modal} />; break;
    case "registrationDetail": body = <RegistrationDetail reg={modal.reg} />; break;
    case "rejectForm": body = <RejectForm reg={modal.reg} />; break;
  }
  return (
    <div className="modal-screen" id="modalScreen" onClick={(e) => e.target === e.currentTarget && closeModal()}>
      <div className="modal-card" role="dialog" aria-modal="true">{body}</div>
    </div>
  );
}

function EventForm({ modal }: { modal: Extract<ModalState, { type: "eventForm" }> }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const e = modal.event;
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const body = {
      title: f.title.trim(), subtitle: f.subtitle.trim(), category: f.category, kind: f.kind, date: f.date.trim(), venue: f.venue.trim(),
      status: f.status, details: f.details.trim(), requirements: f.requirements || "", summary: f.subtitle.trim(), requiresDues: !!f.requiresDues, demo: false,
    };
    wrap(async () => {
      const ok = await run(
        () => (e ? api(`/events/${e.id}`, { method: "PUT", body }) : api("/events", { method: "POST", body })),
        e ? "Арга хэмжээ шинэчлэгдлээ" : "Арга хэмжээ нийтлэгдлээ",
      );
      if (ok) closeModal();
    });
  };
  return (
    <>
      <ModalHeader title={e ? "Арга хэмжээ засах" : "Шинэ арга хэмжээ"} subtitle="МАЗХ Web Admin" />
      <form id="eventForm" onSubmit={submit}>
        <Field name="title" label="Арга хэмжээний нэр" value={e?.title} req />
        <Field name="subtitle" label="Товч тайлбар" value={e?.subtitle} req />
        <div className="field-row">
          <OptionsSelect name="category" label="Ангилал" value={e?.category || "sport"}
            options={[["sport", "Спорт"], ["travel", "Аялал"], ["training", "Сургалт"], ["expo", "Үзэсгэлэн"], ["other", "Бусад"]]} />
          <OptionsSelect name="kind" label="Төрөл" value={e?.kind || "basketball"}
            options={[["sports", "Спортын нэгдсэн арга хэмжээ"], ["billiards", "Биллиард"], ["darts", "Дартс"], ["basketball", "Сагсан бөмбөг"], ["volleyball", "Волейбол"], ["travel", "Аялал / төлөөлөл"], ["training", "Сургалт"], ["expo", "Үзэсгэлэн"], ["nomination", "Бусад"]]} />
        </div>
        <div className="field-row">
          <Field name="date" label="Хугацаа" value={e?.date} req placeholder="2026.11.XX" />
          <Field name="venue" label="Байршил" value={e?.venue} req placeholder="Улаанбаатар" />
        </div>
        <OptionsSelect name="status" label="Бүртгэлийн төлөв" value={e?.status || "upcoming"}
          options={[["open", "Нээлттэй"], ["interest", "Сонирхол авч байгаа"], ["upcoming", "Удахгүй"], ["closed", "Хаагдсан"], ["completed", "Дууссан"]]} />
        <TextArea name="details" label="Дэлгэрэнгүй мэдээлэл" value={e?.details} req />
        <TextArea name="requirements" label="Нөхцөл / журам" value={e?.requirements} />
        <label className="radio-option"><input type="checkbox" name="requiresDues" defaultChecked={!!e?.requiresDues} /> Энэ арга хэмжээнд тухайн жилийн татвар баталгаажсан байх ёстой</label>
        <button type="submit" className="btn gold wide" style={{ marginTop: 10 }} disabled={busy}><Icon name="check" /> Хадгалах, нийтлэх</button>
      </form>
    </>
  );
}

function CompanyForm({ modal }: { modal: Extract<ModalState, { type: "companyForm" }> }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const c = modal.company;
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    wrap(async () => {
      try {
        const same = await api<{ items: Company[] }>(`/companies?limit=100&q=${encodeURIComponent(f.username.trim())}`);
        if (same.items.some((x) => x.username.toLowerCase() === f.username.trim().toLowerCase() && x.id !== c?.id)) {
          toast("Энэ HR нэр өөр компанид бүртгэлтэй байна.");
          return;
        }
      } catch {
        // the server checks the name again on save
      }
      const data = { name: f.name.trim(), username: f.username.trim(), contact: f.contact || "", email: f.email || "" };
      const ok = await run(async () => {
        if (!c) return api("/companies", { method: "POST", body: { ...data, password: f.password } });
        await api(`/companies/${c.id}`, { method: "PUT", body: data });
        // The password is never sent back by the server; a filled field sets a new one.
        if (f.password) await api(`/companies/${c.id}/reset-password`, { method: "POST", body: { password: f.password } });
      }, "Компанийн HR эрх хадгалагдлаа");
      if (ok) closeModal();
    });
  };
  return (
    <>
      <ModalHeader title={c ? "Компанийн HR эрх засах" : "Шинэ компани бүртгэх"} subtitle="МАЗХ удирдлагын систем" />
      <form id="companyForm" onSubmit={submit}>
        <Field name="name" label="Компанийн нэр" value={c?.name} req placeholder="Байгууллагын нэр" />
        <Field name="username" label="HR нэвтрэх нэр" value={c?.username} req placeholder="company.hr" />
        <Field name="password" label="HR нууц код" req={!c} placeholder="6-аас дээш тэмдэгт" />
        <div className="field-row">
          <Field name="contact" label="Холбоо барих утас" value={c?.contact} />
          <Field name="email" label="Имэйл" value={c?.email} />
        </div>
        <button className="btn gold wide" type="submit" disabled={busy}><Icon name="check" /> Хадгалах</button>
      </form>
      <div className="demo-caution">Энэ бол туршилтын кодын бүртгэл. Бодит системд сервер, нууц үгийн хэшлэлт, эрхийн хамгаалалт шаардлагатай.</div>
    </>
  );
}

function DuesForm({ modal }: { modal: Extract<ModalState, { type: "duesForm" }> }) {
  const { feeYear } = useAdminState();
  const year = modal.year || feeYear;
  const { data, error, reload } = useFetch<Due>(`/companies/${modal.companyId}/dues/${year}`);
  return (
    <>
      <ModalHeader title="Гишүүний татвар засах" subtitle={modal.companyName} />
      {error ? <ErrorBox message={error} retry={reload} /> : !data ? <Loading /> : <DuesFields companyId={modal.companyId} year={year} d={data} />}
    </>
  );
}

function DuesFields({ companyId, year, d }: { companyId: number; year: number; d: Due }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const [status, setStatus] = useState<string>(d.status || "unpaid");
  const [paidDate, setPaidDate] = useState(d.paidDate || "");
  // updateDuePreview()
  const preview = status === "paid" ? nextDueFromPaid(paidDate) || "Төлсөн огноог сонгоно уу" : "Төлбөр баталгаажсаны дараа автоматаар тооцно";

  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const y = String(Math.floor(Number(f.year)));
    if (!/^20\d\d$/.test(y)) return toast("Татварын оноо зөв оруулна уу");
    const date = f.status === "paid" ? validPayDate(f.paidDate || "") : "";
    if (f.status === "paid" && !date) return toast("Төлсөн огноог оруулна уу");
    const body = { amount: ANNUAL_FEE_MNT, status: f.status, paidDate: date, dueDate: date ? nextDueFromPaid(date) : "", reference: f.reference || "" };
    wrap(async () => {
      if (await run(() => api(`/companies/${companyId}/dues/${y}`, { method: "PUT", body }), "Татварын хугацаа автоматаар шинэчлэгдлээ")) closeModal();
    });
  };
  return (
    <form id="duesForm" onSubmit={submit}>
      <Field name="year" label="Татварын он" value={year} req placeholder="2027" type="number" />
      <div className="field">
        <label>Жилийн тогтмол татвар</label>
        <div style={{ padding: "13px 15px", borderRadius: 12, background: "#eef4fc", color: "#183b60", fontWeight: 900, fontSize: 17 }}>
          2,500,000 ₮ <span style={{ fontSize: 10, fontWeight: 600, color: "#70839b" }}>Бүх гишүүн байгууллагад ижил</span>
        </div>
      </div>
      <OptionsSelect name="status" label="Төлбөрийн төлөв" value={status} onChange={setStatus}
        options={[["unpaid", "Төлөөгүй"], ["pending", "Шалгуулахаар илгээсэн"], ["paid", "Төлсөн / баталгаажсан"], ["unset", "Төлөв тодорхойгүй"]]} />
      <div className="field">
        <label htmlFor="f-paidDate">Төлсөн огноо</label>
        <input id="f-paidDate" className="input" name="paidDate" type="date" value={paidDate} onChange={(e) => setPaidDate(e.target.value)} autoComplete="off" />
      </div>
      <div className="field">
        <label>Дараагийн төлөх хугацаа (автоматаар)</label>
        <div id="autoDuePreview" style={{ background: "#edf5fc", border: "1px solid #d7e5f4", borderRadius: 11, padding: "13px 15px", color: "#183e61", fontSize: 16, fontWeight: 850 }}>{preview}</div>
        <div className="small-text" style={{ marginTop: 5 }}>Жишээ: 2026.03.18 → 2027.03.18. Тусад нь засах шаардлагагүй.</div>
      </div>
      <Field name="reference" label="Баримт / тайлбар" value={d.reference} />
      <button className="btn gold wide" type="submit" disabled={busy}><Icon name="check" /> Хадгалах</button>
    </form>
  );
}

function NoticeForm({ modal }: { modal: Extract<ModalState, { type: "noticeForm" }> }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const n = modal.notice;
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const body = { title: f.title.trim(), body: f.body.trim(), date: new Date().toLocaleDateString("mn-MN"), audience: f.audience };
    wrap(async () => {
      const ok = await run(
        () => (n ? api(`/notices/${n.id}`, { method: "PUT", body }) : api("/notices", { method: "POST", body })),
        "Мэдэгдэл апп дээр шинэчлэгдлээ",
      );
      if (ok) closeModal();
    });
  };
  return (
    <>
      <ModalHeader title={n ? "Мэдэгдэл засах" : "Мэдэгдэл нийтлэх"} subtitle="МАЗХ-ны мэдээллийн төв" />
      <form id="noticeForm" onSubmit={submit}>
        <Field name="title" label="Гарчиг" value={n?.title} req />
        <TextArea name="body" label="Мэдэгдлийн агуулга" value={n?.body} req />
        <OptionsSelect name="audience" label="Харагдах хүрээ" value={n?.audience || "public"} options={[["public", "Бүгдэд"], ["members", "Зөвхөн нэвтэрсэн гишүүдэд"]]} />
        <button className="btn gold wide" type="submit" disabled={busy}><Icon name="megaphone" /> {n ? "Шинэчлэх" : "Нийтлэх"}</button>
      </form>
    </>
  );
}

function SportSettingsForm({ modal }: { modal: Extract<ModalState, { type: "sportSettings" }> }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const t = sportById(modal.kind)!;
  const info = modal.info;
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const body = { status: f.status, date: f.date.trim(), venue: f.venue.trim() };
    wrap(async () => {
      if (await run(() => api(`/sports/${t.id}/info?year=${info.year}`, { method: "PUT", body }), "Спортын төлөв шинэчлэгдлээ")) closeModal();
    });
  };
  return (
    <>
      <ModalHeader title={`${t.emoji} ${t.name} · ${info.year}`} subtitle="Тэмцээний хугацаа, байршил, бүртгэлийн төлөв" />
      <form id="sportSettingsForm" onSubmit={submit}>
        <OptionsSelect name="status" label="Төлөв" value={info.status} options={[["open", "Бүртгэл нээлттэй"], ["completed", "Тэмцээн дууссан"]]} />
        <Field name="date" label="Огноо / хугацаа" value={info.date} req />
        <Field name="venue" label="Байршил" value={info.venue} req />
        <button type="submit" className="btn gold wide" disabled={busy}><Icon name="check" /> Хадгалах</button>
      </form>
      <div className="demo-caution">Бодит МАЗХ сервертэй холбогдоогүй демо тохиргоо.</div>
    </>
  );
}

function MatchForm({ modal }: { modal: Extract<ModalState, { type: "matchForm" }> }) {
  const kind = modal.kind;
  const m = modal.match;
  // The season year comes from the server (info without ?year=)
  const info = useFetch<SportInfo>(`/sports/${kind}/info`);
  const regs = useFetchAll<Registration>(`/registrations?status=approved&sportKind=${kind}`);
  const error = info.error || regs.error;
  return (
    <>
      <ModalHeader title={m ? "Тоглолтын оноо засах" : "Тоглолт нэмэх"} subtitle={sportById(kind)?.name || "Спорт"} />
      {error ? <ErrorBox message={error} retry={() => { info.reload(); regs.reload(); }} />
        : !info.data || !regs.data ? <Loading />
          : <MatchFields kind={kind} match={m} approved={regs.data.filter((r) => r.sportYear === info.data!.year)} />}
      <div className="admin-help">Зөвхөн баталгаажсан багуудыг жагсаалтаас сонгоно. Нэмсэн тоглолт HR болон зочны апп дээр харагдана.</div>
    </>
  );
}

function MatchFields({ kind, match: m, approved }: { kind: SportKind; match?: SportMatch; approved: Registration[] }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const options: [string, string][] = [["", "Баг сонгох"], ...approved.map((r): [string, string] => [String(r.id), `${r.company?.name ?? ""} · ${r.teamName}`])];
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const ids = approved.map((r) => String(r.id));
    if (!ids.includes(f.teamA) || !ids.includes(f.teamB) || f.teamA === f.teamB) return toast("Батлагдсан хоёр өөр баг сонгоно уу");
    const a = Number(f.scoreA), b = Number(f.scoreB);
    if (f.scoreA === "" || f.scoreB === "" || !Number.isFinite(a) || !Number.isFinite(b) || a < 0 || b < 0) return toast("Оноо зөв оруулна уу");
    const body = { stage: f.stage, zone: f.zone, teamARegId: Number(f.teamA), teamBRegId: Number(f.teamB), scoreA: a, scoreB: b, when: f.when || "" };
    wrap(async () => {
      const ok = await run(
        () => (m ? api(`/sports/${kind}/matches/${m.id}`, { method: "PUT", body }) : api(`/sports/${kind}/matches`, { method: "POST", body })),
        "Тоглолтын оноо апп дээр шинэчлэгдлээ",
      );
      if (ok) closeModal();
    });
  };
  return (
    <form id="matchForm" onSubmit={submit}>
      <OptionsSelect name="stage" label="Шат" value={m?.stage || "zones"} options={[["zones", "Зоны тоглолт"], ["quarter", "Шөвгийн 8"], ["semi", "Шөвгийн 4"], ["final", "Финал"]]} />
      <OptionsSelect name="zone" label="Зон" value={m?.zone || "A"} options={[["A", "A зон"], ["B", "B зон"], ["C", "C зон"], ["D", "D зон"], ["-", "Зонгүй"]]} />
      <OptionsSelect name="teamA" label="А баг" value={m?.teamARegId ? String(m.teamARegId) : ""} options={options} />
      <OptionsSelect name="teamB" label="Б баг" value={m?.teamBRegId ? String(m.teamBRegId) : ""} options={options} />
      <div className="field-row">
        <Field name="scoreA" label="А багийн оноо" value={m?.scoreA ?? 0} req placeholder="0" type="number" />
        <Field name="scoreB" label="Б багийн оноо" value={m?.scoreB ?? 0} req placeholder="0" type="number" />
      </div>
      <Field name="when" label="Огноо / цаг" value={m?.when || ""} />
      <button className="btn gold wide" type="submit" disabled={busy}><Icon name="check" /> Тоглолт хадгалах</button>
    </form>
  );
}

// reg-approve from the table or the detail modal
export const approveRegistration = (id: number) =>
  run(() => api(`/registrations/${id}/approve`, { method: "POST", body: {} }), "Бүртгэлийн төлөв өөрчлөгдлөө");

function RegistrationDetail({ reg: r }: { reg: Registration }) {
  const { closeModal, openModal } = useAdminState();
  const [busy, wrap] = useBusy();
  return (
    <>
      <ModalHeader title={r.teamName} subtitle={r.company?.name ?? ""} />
      <div className="admin-detail-stack">
        <div><b>Арга хэмжээ</b><span>{r.event?.title || ""}</span></div>
        <div><b>Төрөл</b><span>{sportById(r.sportKind)?.name || r.gender || "Төлөөлөгч"}</span></div>
        <div><b>Ахлагч / холбоо</b><span>{r.captain} · {r.phone}</span></div>
        <div><b>Төлөв</b><span>{statusName(r.status)}</span></div>
      </div>
      <h3>Оролцогчид ({r.players.length})</h3>
      <div className="admin-detail-stack">
        {r.players.map((p, i) => <div key={i}><b>{i + 1}.</b><span>{p.name} {p.sub || ""}</span></div>)}
      </div>
      <p className="small-text">{r.note || ""}</p>
      <div className="admin-actions">
        <button className="btn gold" type="button" disabled={busy} onClick={() => wrap(async () => { if (await approveRegistration(r.id)) closeModal(); })}>Батлах</button>
        <button className="btn danger" type="button" onClick={() => openModal({ type: "rejectForm", reg: r })}>Татгалзах</button>
      </div>
    </>
  );
}

// The server needs a reason (adminNote) to reject; the reference HTML had no such field.
function RejectForm({ reg: r }: { reg: Registration }) {
  const { closeModal } = useAdminState();
  const [busy, wrap] = useBusy();
  const submit = (ev: FormEvent<HTMLFormElement>) => {
    ev.preventDefault();
    const f = formData(ev);
    const adminNote = (f.adminNote || "").trim();
    if (!adminNote) return toast("Татгалзсан шалтгаанаа оруулна уу");
    wrap(async () => {
      if (await run(() => api(`/registrations/${r.id}/reject`, { method: "POST", body: { adminNote } }), "Бүртгэлийн төлөв өөрчлөгдлөө")) closeModal();
    });
  };
  return (
    <>
      <ModalHeader title="Татгалзах" subtitle={`${r.teamName} · ${r.company?.name ?? ""}`} />
      <form id="rejectForm" onSubmit={submit}>
        <TextArea name="adminNote" label="Татгалзсан шалтгаан" value={r.adminNote} req />
        <button className="btn danger wide" type="submit" disabled={busy}><Icon name="close" /> Татгалзах</button>
      </form>
    </>
  );
}
