"use client";

import { useEffect, useState, type ReactNode } from "react";
import Image from "next/image";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import {
  Building2, CalendarDays, ChevronDown, ClipboardList, KeyRound, LayoutDashboard, Loader2, LogOut, Megaphone, Menu, PanelLeftClose, PanelLeftOpen,
  ShieldCheck, Trophy, Wallet, type LucideIcon,
} from "lucide-react";
import { PasswordChange } from "@/components/password-change";
import { ErrorState } from "@/components/states";
import { ThemeToggle } from "@/components/theme-toggle";
import { Button } from "@/components/ui/button";
import { DropdownMenu, DropdownMenuContent, DropdownMenuItem, DropdownMenuSeparator, DropdownMenuTrigger } from "@/components/ui/dropdown-menu";
import { Sheet, SheetContent, SheetDescription, SheetTitle } from "@/components/ui/sheet";
import { AdminContext, clearToken, useToken } from "@/lib/auth";
import { useFetch } from "@/lib/hooks";
import { roleName } from "@/lib/labels";
import { useHydrated, useLocal, writeLocal } from "@/lib/storage";
import type { Admin } from "@/lib/types";
import { cn } from "@/lib/utils";

type NavItem = { href: string; label: string; icon: LucideIcon; superadmin?: boolean };
const NAV: NavItem[] = [
  { href: "/dashboard", label: "Хянах самбар", icon: LayoutDashboard },
  { href: "/companies", label: "Гишүүн компаниуд", icon: Building2 },
  { href: "/dues", label: "Гишүүнчлэлийн татвар", icon: Wallet },
  { href: "/events", label: "Арга хэмжээ", icon: CalendarDays },
  { href: "/registrations", label: "Бүртгэлүүд", icon: ClipboardList },
  { href: "/notices", label: "Мэдэгдэл", icon: Megaphone },
  { href: "/sports", label: "Спорт", icon: Trophy },
  { href: "/admins", label: "Админууд", icon: ShieldCheck, superadmin: true },
];

const COLLAPSED = "mra-admin-sidebar";

function Sidebar({ admin, collapsed, onNavigate }: { admin: Admin; collapsed: boolean; onNavigate?: () => void }) {
  const pathname = usePathname();
  return (
    <div className="flex h-full flex-col bg-sidebar text-sidebar-foreground">
      <div className="p-3">
        <div className={cn("flex h-14 items-center overflow-hidden rounded-xl bg-white", "justify-center")}>
          {/* Collapsed: the inner box crops the wide logo down to its emblem */}
          <div className={cn("overflow-hidden", collapsed && "w-7")}>
            <Image src="/logo.png" alt="МАЗХ" width={188} height={47} priority unoptimized className={cn("max-w-none", collapsed && "-ml-2.5")} />
          </div>
        </div>
      </div>
      <nav aria-label="Үндсэн цэс" className="flex-1 space-y-1 overflow-y-auto px-3 py-2">
        {NAV.filter((n) => !n.superadmin || admin.role === "superadmin").map(({ href, label, icon: Icon }) => {
          const active = pathname === href || pathname.startsWith(`${href}/`);
          return (
            <Link
              key={href}
              href={href}
              onClick={onNavigate}
              title={collapsed ? label : undefined}
              aria-label={label}
              aria-current={active ? "page" : undefined}
              className={cn(
                "flex h-10 items-center gap-3 rounded-lg px-3 text-sm font-medium transition-colors outline-none hover:bg-sidebar-accent hover:text-sidebar-accent-foreground focus-visible:ring-2 focus-visible:ring-sidebar-ring",
                active && "bg-sidebar-accent text-sidebar-accent-foreground",
                collapsed && "justify-center px-0",
              )}
            >
              <Icon className={cn("size-4.5 shrink-0", active && "text-gold")} />
              {!collapsed && <span className="truncate">{label}</span>}
            </Link>
          );
        })}
      </nav>
    </div>
  );
}

const Splash = () => (
  <div className="flex min-h-dvh items-center justify-center" role="status" aria-label="Ачаалж байна">
    <Loader2 className="size-6 animate-spin text-muted-foreground" />
  </div>
);

export function Shell({ children }: { children: ReactNode }) {
  const hydrated = useHydrated();
  const token = useToken();
  const router = useRouter();

  useEffect(() => {
    if (hydrated && !token) router.replace("/login");
  }, [hydrated, token, router]);

  if (!hydrated || !token) return <Splash />;
  // key: another account's login never shows the previous admin
  return <Frame key={token}>{children}</Frame>;
}

function Frame({ children }: { children: ReactNode }) {
  const { data: admin, error, reload } = useFetch<Admin>("/auth/me");
  const collapsed = useLocal(COLLAPSED) === "1";
  const [menu, setMenu] = useState(false);
  const [password, setPassword] = useState(false);

  if (error) return <ErrorState message={error} retry={reload} />;
  if (!admin) return <Splash />;

  return (
    <AdminContext.Provider value={admin}>
      <a href="#main" className="sr-only focus:not-sr-only focus:fixed focus:top-2 focus:left-2 focus:z-50 focus:rounded-lg focus:bg-card focus:p-3">Үндсэн хэсэг рүү</a>
      <aside className={cn("fixed inset-y-0 left-0 z-30 hidden transition-[width] lg:block", collapsed ? "w-18" : "w-64")}>
        <Sidebar admin={admin} collapsed={collapsed} />
      </aside>
      <Sheet open={menu} onOpenChange={setMenu}>
        <SheetContent side="left" showCloseButton={false} className="w-72! gap-0 border-0 p-0">
          <SheetTitle className="sr-only">Цэс</SheetTitle>
          <SheetDescription className="sr-only">Үндсэн цэс</SheetDescription>
          <Sidebar admin={admin} collapsed={false} onNavigate={() => setMenu(false)} />
        </SheetContent>
      </Sheet>
      <PasswordChange open={password} onClose={() => setPassword(false)} />
      <div className={cn("transition-[padding]", collapsed ? "lg:pl-18" : "lg:pl-64")}>
        <header className="sticky top-0 z-20 flex h-14 items-center gap-2 border-b bg-card px-4">
          <Button variant="ghost" size="icon" className="lg:hidden" aria-label="Цэс нээх" onClick={() => setMenu(true)}><Menu /></Button>
          <Button variant="ghost" size="icon" className="hidden lg:inline-flex" aria-label={collapsed ? "Цэс дэлгэх" : "Цэс хураах"} onClick={() => writeLocal(COLLAPSED, collapsed ? null : "1")}>
            {collapsed ? <PanelLeftOpen /> : <PanelLeftClose />}
          </Button>
          <div className="ml-auto flex min-w-0 items-center gap-2">
            <ThemeToggle />
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button variant="ghost" className="h-11 min-w-0 gap-2" aria-label="Хэрэглэгчийн цэс">
                  <span className="min-w-0 text-right leading-tight">
                    <span className="block truncate text-sm font-semibold">{admin.name}</span>
                    <span className="block text-xs font-normal text-muted-foreground">{roleName(admin.role)}</span>
                  </span>
                  <ChevronDown className="text-muted-foreground" />
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-48">
                <DropdownMenuItem className="py-2" onSelect={() => setPassword(true)}><KeyRound />Нууц үг солих</DropdownMenuItem>
                <DropdownMenuSeparator />
                <DropdownMenuItem className="py-2" onSelect={clearToken}><LogOut />Гарах</DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </header>
        <main id="main" className="mx-auto max-w-7xl p-4 sm:p-6">{children}</main>
      </div>
    </AdminContext.Provider>
  );
}
