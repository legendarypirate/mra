"use client";

// renderAdminLogin() + the adminLoginForm submit from the reference HTML
import { useEffect, useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import Image from "next/image";
import { Icon } from "@/components/icon";
import { api, ApiError } from "@/lib/api";
import { setToken, useToken } from "@/lib/auth";
import { toast } from "@/lib/toast";
import type { Admin } from "@/lib/types";

export function LoginForm() {
  const router = useRouter();
  const token = useToken();
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (token) router.replace("/dashboard");
  }, [token, router]);

  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const f = new FormData(e.currentTarget);
    const username = String(f.get("username") || "").trim();
    const password = String(f.get("password") || "");
    setBusy(true);
    try {
      const res = await api<{ token: string; admin: Admin }>("/login", { method: "POST", body: { username, password } });
      setToken(res.token);
      toast("МАЗХ админ эрхээр нэвтэрлээ");
    } catch (err) {
      // 401: the reference HTML's wording; anything else (rate limit, network) keeps the server's message
      toast(err instanceof ApiError && err.status === 401 ? "Админы нэр эсвэл код буруу байна." : err instanceof Error ? err.message : "Алдаа гарлаа.");
      setBusy(false);
    }
  }

  return (
    <div className="mra-auth-backdrop">
      <div className="mra-auth-card">
        <div className="mra-auth-logo">
          <Image src="/logo.png" alt="Монголын авто замчдын холбоо" width={297} height={74} priority unoptimized />
        </div>
        <div className="mra-auth-kicker">MRA MANAGEMENT CONSOLE</div>
        <h1>Удирдлагын систем</h1>
        <p className="mra-auth-desc">Энэ хуудас нь МАЗХ-ны админд зориулагдсан. Компанийн HR болон зочин хэрэглэгчдийн апп тусдаа ажиллана.</p>
        <form id="adminLoginForm" onSubmit={submit}>
          <label>Админы нэвтрэх нэр<input name="username" type="text" placeholder="mra.admin" required autoComplete="username" autoCapitalize="none" /></label>
          <label>Нууц код<input name="password" type="password" placeholder="Нууц код" required autoComplete="current-password" /></label>
          <button type="submit" disabled={busy}><Icon name="lock" size={17} /> Удирдлагын самбарт нэвтрэх</button>
        </form>
        {/* The HTML's «Демо эрх mra.admin / admin2026» footer is left out: those were demo-only credentials. */}
      </div>
    </div>
  );
}
