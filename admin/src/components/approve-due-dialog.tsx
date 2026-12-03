"use client";

import { useState, type FormEvent } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { api } from "@/lib/api";
import { run } from "@/lib/hooks";
import { moneyTotal } from "@/lib/labels";
import type { Due } from "@/lib/types";

type Props = { due: Due | null; onClose: () => void; onDone: () => void };

export function ApproveDueDialog({ due, onClose, onDone }: Props) {
  // Keep the last receipt visible while the dialog fades out
  const [shown, setShown] = useState(due);
  if (due && due !== shown) setShown(due);
  return (
    <Dialog open={!!due} onOpenChange={(o) => !o && onClose()}>
      <DialogContent>
        {shown && <Form due={shown} onClose={onClose} onDone={onDone} />}
      </DialogContent>
    </Dialog>
  );
}

function Form({ due, onClose, onDone }: { due: Due; onClose: () => void; onDone: () => void }) {
  const [text, setText] = useState(due.amount > 0 ? String(due.amount) : "");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const amount = Number(text);
  const valid = text.trim() !== "" && Number.isFinite(amount) && amount > 0;

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    if (!valid) return setError("0-ээс их дүн оруулна уу.");
    setBusy(true);
    const ok = await run(() => api(`/dues/${due.id}/approve`, { method: "POST", body: { amount } }), "Төлбөр баталгаажлаа.");
    setBusy(false);
    if (ok) onClose();
    onDone();
  }

  return (
    <form onSubmit={submit} noValidate className="space-y-4">
      <DialogHeader>
        <DialogTitle>Төлбөр батлах уу?</DialogTitle>
        <DialogDescription>{due.company?.name} · {due.year} оны татвар</DialogDescription>
      </DialogHeader>
      <dl className="grid grid-cols-2 gap-3 rounded-lg bg-muted p-3 text-sm">
        <div className="min-w-0"><dt className="text-xs text-muted-foreground">Баримт</dt><dd className="font-medium break-words">{due.reference || "—"}</dd></div>
        <div><dt className="text-xs text-muted-foreground">Төлсөн огноо</dt><dd className="font-medium">{due.paidDate || "—"}</dd></div>
      </dl>
      <div className="space-y-1.5">
        <Label htmlFor="approve-amount">Төлсөн дүн (₮)</Label>
        <Input
          id="approve-amount"
          className="h-10"
          type="number"
          inputMode="decimal"
          step="any"
          value={text}
          aria-invalid={error ? true : undefined}
          aria-describedby="approve-amount-hint"
          onChange={(e) => {
            setText(e.target.value);
            setError("");
          }}
        />
        <p id="approve-amount-hint" className={error ? "text-xs text-destructive" : "text-xs text-muted-foreground"}>
          {error || (valid ? moneyTotal(amount) : "Дүн оруулаагүй байна. Баримтын дүнг оруулна уу.")}
        </p>
      </div>
      <div className="flex justify-end gap-2">
        <Button type="button" variant="outline" size="lg" onClick={onClose}>Болих</Button>
        <Button type="submit" size="lg" disabled={busy}>{busy && <Loader2 className="animate-spin" />}Батлах</Button>
      </div>
    </form>
  );
}
