"use client";

import { useState } from "react";
import { Plus, X } from "lucide-react";
import { FormDrawer, type Field } from "@/components/form-drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { api } from "@/lib/api";
import type { Option } from "@/lib/labels";
import type { Registration } from "@/lib/types";

type Player = { key: number; name: string; sub: string };

// Same choices as the app's registration form
const SPORT = ["Эрэгтэй", "Эмэгтэй", "Холимог"];
const OTHER = ["Оролцогч", "Сонирхол"];
const MAX_PLAYERS = 100;

function fieldsFor(reg: Registration): Field[] {
  const sport = reg.event.category === "sport";
  const genders: Option[] = (sport ? SPORT : OTHER).map((g) => ({ value: g, label: g === "Сонирхол" ? "Оролцох сонирхол" : g }));
  return [
    { name: "teamName", label: sport ? "Багийн нэр" : "Төлөөллийн нэр" },
    { name: "gender", label: "Ангилал", type: "select", options: genders },
    { name: "captain", label: sport ? "Багийн ахлагч" : "Хариуцсан ажилтан", half: true },
    { name: "phone", label: "Утас", half: true },
    { name: "note", label: "Нэмэлт тайлбар", type: "textarea" },
  ];
}

export function EditDrawer({ reg, onClose, onSaved }: {
  reg: Registration | null; onClose: () => void; onSaved: (saved: Partial<Registration>) => void;
}) {
  // key: fresh form for each opened registration
  return reg ? <Edit key={reg.id} reg={reg} onClose={onClose} onSaved={onSaved} /> : null;
}

function Edit({ reg, onClose, onSaved }: { reg: Registration; onClose: () => void; onSaved: (saved: Partial<Registration>) => void }) {
  const [players, setPlayers] = useState<Player[]>(() => reg.players.map((p, key) => ({ key, ...p })));
  const change = (key: number, patch: Partial<Player>) => setPlayers((all) => all.map((p) => (p.key === key ? { ...p, ...patch } : p)));
  const add = () => setPlayers((all) => [...all, { key: Math.max(-1, ...all.map((p) => p.key)) + 1, name: "", sub: "" }]);

  async function save(values: Record<string, unknown>) {
    const named = players.filter((p) => p.name.trim()).map(({ name, sub }) => ({ name, sub }));
    if (!named.length) throw new Error("Дор хаяж нэг хүний нэр оруулна уу.");
    const saved = await api<Registration>(`/registrations/${reg.id}`, { method: "PUT", body: { ...values, players: named } });
    onSaved(saved);
  }

  return (
    <FormDrawer
      open
      onClose={onClose}
      onSaved={() => {}}
      title="Бүртгэл засах"
      description={`${reg.company.name} · ${reg.event.title}`}
      fields={fieldsFor(reg)}
      initial={{ ...reg }}
      onSubmit={save}
      after={
        <fieldset className="space-y-2">
          <legend className="mb-2 text-sm font-medium">Тоглогчид / оролцогчид ({players.length})</legend>
          {players.map((p, i) => (
            <div key={p.key} className="flex gap-2">
              <Input className="h-9 flex-3" aria-label={`${i + 1}-р хүний нэр`} placeholder="Нэр" value={p.name} onChange={(e) => change(p.key, { name: e.target.value })} />
              <Input className="h-9 flex-2" aria-label={`${i + 1}-р хүний дугаар / үүрэг`} placeholder="Дугаар / үүрэг" value={p.sub} onChange={(e) => change(p.key, { sub: e.target.value })} />
              <Button type="button" variant="ghost" size="icon-lg" className="text-destructive hover:text-destructive" aria-label={`${i + 1}-р хүнийг хасах`} onClick={() => setPlayers((all) => all.filter((x) => x.key !== p.key))}><X /></Button>
            </div>
          ))}
          <Button type="button" variant="outline" size="lg" disabled={players.length >= MAX_PLAYERS} onClick={add}><Plus />Хүн нэмэх</Button>
        </fieldset>
      }
    />
  );
}
