"use client";

import { useEffect, type ReactNode } from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { AdminContext, clearToken, useToken } from "@/lib/auth";
import { useFetch } from "@/lib/hooks";
import { useHydrated } from "@/lib/storage";
import { toast } from "@/lib/toast";
import type { Admin, Page, Registration } from "@/lib/types";
import { AdminStateProvider } from "./admin-context";
import { Icon } from "./icon";
import type { IconName } from "./icon-sprite";
import { ErrorBox } from "./states";

// adminSidebar() / adminButtons() / renderAdmin() names
const TABS: { href: string; name: string; short: string; title: string; icon: IconName }[] = [
  { href: "/dashboard", name: "Ерөнхий самбар", short: "Самбар", title: "Ерөнхий самбар", icon: "home" },
  { href: "/events", name: "Арга хэмжээ", short: "Event", title: "Арга хэмжээ", icon: "calendar" },
  { href: "/sports", name: "Спорт / тоглолт", short: "Спорт", title: "Спорт / тоглолт", icon: "trophy" },
  { href: "/registrations", name: "Бүртгэлүүд", short: "Бүртгэл", title: "Бүртгэлүүд", icon: "users" },
  { href: "/fees", name: "Жилийн татвар", short: "Татвар", title: "Жилийн гишүүний татвар", icon: "credit" },
  { href: "/companies", name: "Компани / HR", short: "Компани", title: "Компани / HR", icon: "building" },
  { href: "/notices", name: "Мэдэгдэл", short: "Мэдэгдэл", title: "Мэдээ, мэдэгдэл", icon: "bell" },
  { href: "/reports", name: "Тайлан / өгөгдөл", short: "Тайлан", title: "Тайлан / өгөгдөл", icon: "download" },
];

function logout() {
  clearToken();
  toast("Админ системээс гарлаа");
}

export function Shell({ children }: { children: ReactNode }) {
  const hydrated = useHydrated();
  const token = useToken();
  const router = useRouter();

  useEffect(() => {
    if (hydrated && !token) router.replace("/login");
  }, [hydrated, token, router]);

  if (!hydrated || !token) return null;
  // key: another account's login never shows the previous admin
  return <Frame key={token}>{children}</Frame>;
}

function Frame({ children }: { children: ReactNode }) {
  const { data: admin, error, reload } = useFetch<Admin>("/auth/me");
  const pending = useFetch<Page<Registration>>("/registrations?status=pending&limit=1");
  const pathname = usePathname();
  const router = useRouter();

  if (error) return <div className="admin-shell" style={{ padding: 32, display: "block" }}><ErrorBox message={error} retry={reload} /></div>;
  if (!admin) return null;

  const tab = TABS.find((t) => pathname === t.href || pathname.startsWith(`${t.href}/`)) ?? TABS[0];
  const pendingCount = pending.data?.total ?? 0;

  return (
    <AdminContext.Provider value={admin}>
      <AdminStateProvider>
        <div className="admin-shell">
          <aside className="admin-sidebar">
            <div className="admin-side-brand admin-logo-brand">
              <Image src="/logo.png" alt="Монголын авто замчдын холбоо" width={297} height={74} priority unoptimized />
              <div><strong>УДИРДЛАГЫН ТӨВ</strong><small>MRA Management Console</small></div>
            </div>
            <div className="admin-side-caption">УДИРДЛАГЫН ЦЭС</div>
            {TABS.map((t) => (
              <Link key={t.href} href={t.href} className={`admin-nav ${t === tab ? "active" : ""}`} aria-current={t === tab ? "page" : undefined}>
                <Icon name={t.icon} /><span>{t.name}</span>
                {t.href === "/registrations" && pendingCount > 0 && <i>{pendingCount}</i>}
              </Link>
            ))}
            <div className="admin-side-bottom">
              <span className="admin-connection-dot"></span> Нэг мэдээллийн сан · Demo
              <div className="small-text" style={{ color: "#9db5d4", margin: "9px 0" }}>Гишүүн компани, event, татвар, бүртгэл хоорондоо уялдана.</div>
              <button className="admin-outline" type="button" onClick={logout}><Icon name="left" size={15} /> Гарах</button>
            </div>
          </aside>
          <div className="admin-workspace">
            <div className="admin-topbar">
              <div className="admin-breadcrumb">МОНГОЛЫН АВТО ЗАМЧДЫН ХОЛБОО <span>/ {tab.title}</span></div>
              <div className="admin-topbar-actions">
                <span className="admin-top-date">MRA CONNECT · 2026</span>
                <button className="btn soft small" type="button" onClick={logout}><Icon name="left" size={15} /> Гарах</button>
              </div>
            </div>
            <div className="admin-mobile-menu">
              {TABS.map((t) => (
                <button key={t.href} type="button" className={t === tab ? "active" : ""} onClick={() => router.push(t.href)}>{t.short}</button>
              ))}
              <button type="button" onClick={logout}>✕ Буцах</button>
            </div>
            <div className="admin-content-area">
              <main className="admin-main" id="main">
                <div className="admin-top">
                  <div>
                    <span className="admin-heading-kicker">MANAGEMENT CONSOLE</span>
                    <h1>{tab.title}</h1>
                    <p>Мэдээллийг удирдаж, хэрэглэгчийн апп дээр шууд шалгана.</p>
                  </div>
                  <span className="admin-status-chip"><span>●</span> Демо сан идэвхтэй</span>
                </div>
                {children}
              </main>
              {/* TODO: «Аппын шууд харагдац» live phone preview (adminPreview() in the reference HTML) */}
            </div>
          </div>
        </div>
      </AdminStateProvider>
    </AdminContext.Provider>
  );
}
