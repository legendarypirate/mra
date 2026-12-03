"use client";

import { useEffect, useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import Image from "next/image";
import { Eye, EyeOff, Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { ThemeToggle } from "@/components/theme-toggle";
import { api } from "@/lib/api";
import { setToken, useToken } from "@/lib/auth";
import type { Admin } from "@/lib/types";

export function LoginForm() {
  const router = useRouter();
  const token = useToken();
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [visible, setVisible] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");

  useEffect(() => {
    if (token) router.replace("/dashboard");
  }, [token, router]);

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (!username.trim() || !password) return setError("Нэвтрэх нэр, нууц үгээ оруулна уу.");
    setBusy(true);
    setError("");
    try {
      const res = await api<{ token: string; admin: Admin }>("/auth/login", { method: "POST", body: { username, password } });
      setToken(res.token);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Алдаа гарлаа.");
      setBusy(false);
    }
  }

  return (
    <main className="relative flex min-h-dvh items-center justify-center bg-sidebar p-4">
      <div className="absolute top-4 right-4 text-sidebar-foreground"><ThemeToggle /></div>
      <div className="w-full max-w-sm overflow-hidden rounded-2xl bg-card shadow-2xl">
        <div className="flex justify-center border-b-4 border-gold bg-white px-6 py-6">
          <Image src="/logo.png" alt="Монголын авто замчдын холбоо" width={240} height={60} priority unoptimized />
        </div>
        <form onSubmit={submit} noValidate className="space-y-4 p-6">
          <div>
            <h1 className="text-lg font-semibold">Админ нэвтрэлт</h1>
            <p className="text-sm text-muted-foreground">MRA Connect удирдлагын хэсэг</p>
          </div>
          <div className="space-y-1.5">
            <Label htmlFor="username">Нэвтрэх нэр</Label>
            <Input id="username" className="h-10" autoComplete="username" autoCapitalize="none" value={username} onChange={(e) => setUsername(e.target.value)} />
          </div>
          <div className="space-y-1.5">
            <Label htmlFor="password">Нууц үг</Label>
            <div className="relative">
              <Input id="password" className="h-10 pr-10" type={visible ? "text" : "password"} autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} />
              <Button type="button" variant="ghost" size="icon" className="absolute top-1 right-1" aria-label={visible ? "Нууц үг нуух" : "Нууц үг харах"} onClick={() => setVisible(!visible)}>
                {visible ? <EyeOff /> : <Eye />}
              </Button>
            </div>
          </div>
          {error && <p role="alert" className="rounded-lg bg-tag-red-bg px-3 py-2 text-sm text-tag-red">{error}</p>}
          <Button type="submit" className="h-10 w-full" disabled={busy}>
            {busy && <Loader2 className="animate-spin" />}Нэвтрэх
          </Button>
        </form>
      </div>
    </main>
  );
}
