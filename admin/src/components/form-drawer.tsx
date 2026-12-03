"use client";

import { useState, type FormEvent, type ReactNode } from "react";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { NativeSelect, NativeSelectOption } from "@/components/ui/native-select";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Switch } from "@/components/ui/switch";
import { Textarea } from "@/components/ui/textarea";
import { run } from "@/lib/hooks";
import type { Option } from "@/lib/labels";
import { cn } from "@/lib/utils";

export type Field = {
  name: string;
  label: string;
  type?: "text" | "textarea" | "number" | "date" | "select" | "switch" | "password" | "email";
  options?: Option[];
  required?: boolean;
  half?: boolean; // two fields side by side
  hint?: string;
  placeholder?: string;
  step?: string;
};

export type Values = Record<string, string | boolean>;

type Props = {
  open: boolean;
  onClose: () => void;
  title: string;
  description?: string;
  fields: Field[];
  initial: Record<string, unknown>;
  // numbers are already converted; throw to show an error and keep the drawer open
  onSubmit: (values: Record<string, unknown>) => Promise<unknown>;
  onSaved: () => void;
  success?: string;
  submitLabel?: string;
  children?: ReactNode; // above the fields
  after?: ReactNode; // below the fields
};

export function FormDrawer(current: Props) {
  // While the drawer slides out, keep showing what it showed when it was open
  const [props, setProps] = useState(current);
  if (current.open && props !== current) setProps(current);
  return (
    <Sheet open={current.open} onOpenChange={(o) => !o && current.onClose()}>
      <SheetContent className="w-full! gap-0 sm:max-w-lg!">
        <SheetHeader className="border-b pr-12">
          <SheetTitle>{props.title}</SheetTitle>
          <SheetDescription className={props.description ? "" : "sr-only"}>{props.description ?? props.title}</SheetDescription>
        </SheetHeader>
        {/* Sheet unmounts its content when closed, so the form always starts fresh */}
        <Form {...props} />
      </SheetContent>
    </Sheet>
  );
}

function startValue(field: Field, value: unknown): string | boolean {
  if (field.type === "switch") return Boolean(value);
  if (value === undefined || value === null) return field.type === "select" ? (field.options?.[0]?.value ?? "") : "";
  return String(value);
}

function Form({ fields, initial, onSubmit, onSaved, onClose, success = "Хадгалагдлаа.", submitLabel = "Хадгалах", children, after }: Props) {
  const [values, setValues] = useState<Values>(() => Object.fromEntries(fields.map((f) => [f.name, startValue(f, initial[f.name])])));
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [busy, setBusy] = useState(false);

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    const found: Record<string, string> = {};
    const out: Record<string, unknown> = {};
    for (const f of fields) {
      const v = values[f.name];
      const text = typeof v === "string" ? v.trim() : "";
      if (f.required && f.type !== "switch" && !text) found[f.name] = "Энэ талбарыг бөглөнө үү.";
      if (f.type === "number") {
        if (!text) {
          found[f.name] = "Тоо оруулна уу.";
          continue;
        }
        if (!Number.isFinite(Number(text))) found[f.name] = "Тоо оруулна уу.";
        out[f.name] = Number(text);
      } else out[f.name] = v;
    }
    setErrors(found);
    const bad = fields.find((f) => found[f.name]);
    if (bad) return document.getElementById(`f-${bad.name}`)?.focus();
    setBusy(true);
    const ok = await run(() => onSubmit(out), success);
    setBusy(false);
    if (ok) {
      onSaved();
      onClose();
    }
  }

  const change = (name: string, value: string | boolean) => setValues((v) => ({ ...v, [name]: value }));

  return (
    <form onSubmit={submit} noValidate className="flex min-h-0 flex-1 flex-col">
      <div className="grid min-h-0 flex-1 grid-cols-2 content-start gap-4 overflow-y-auto p-4">
        {children && <div className="col-span-2">{children}</div>}
        {fields.map((f) => {
          const id = `f-${f.name}`;
          const value = values[f.name];
          const common = {
            id,
            "aria-invalid": errors[f.name] ? true : undefined,
            "aria-describedby": errors[f.name] || f.hint ? `${id}-hint` : undefined,
            placeholder: f.placeholder,
          };
          return (
            <div key={f.name} className={cn("space-y-1.5", f.half ? "col-span-1" : "col-span-2", f.type === "switch" && "flex items-center justify-between gap-3 space-y-0 rounded-lg border p-3", f.type === "switch" && f.half && "max-sm:col-span-2")}>
              <Label htmlFor={id}>{f.label}{f.required && <span className="text-destructive">*</span>}</Label>
              {f.type === "textarea" ? (
                <Textarea {...common} rows={4} value={value as string} onChange={(e) => change(f.name, e.target.value)} />
              ) : f.type === "select" ? (
                <NativeSelect {...common} className="w-full [&_select]:h-9" value={value as string} onChange={(e) => change(f.name, e.target.value)}>
                  {f.options?.map((o) => <NativeSelectOption key={o.value} value={o.value}>{o.label}</NativeSelectOption>)}
                </NativeSelect>
              ) : f.type === "switch" ? (
                <Switch id={id} checked={value as boolean} onCheckedChange={(v) => change(f.name, v)} />
              ) : (
                <Input
                  {...common}
                  className="h-9"
                  type={f.type ?? "text"}
                  step={f.type === "number" ? (f.step ?? "any") : undefined}
                  autoComplete={f.type === "password" ? "new-password" : "off"}
                  value={value as string}
                  onChange={(e) => change(f.name, e.target.value)}
                />
              )}
              {(errors[f.name] || f.hint) && (
                <p id={`${id}-hint`} className={cn("text-xs", errors[f.name] ? "text-destructive" : "text-muted-foreground")}>{errors[f.name] ?? f.hint}</p>
              )}
            </div>
          );
        })}
        {after && <div className="col-span-2">{after}</div>}
      </div>
      <div className="flex justify-end gap-2 border-t p-4">
        <Button type="button" variant="outline" size="lg" onClick={onClose}>Болих</Button>
        <Button type="submit" size="lg" disabled={busy}>{busy && <Loader2 className="animate-spin" />}{submitLabel}</Button>
      </div>
    </form>
  );
}
