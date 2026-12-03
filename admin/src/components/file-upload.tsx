"use client";

import { useEffect, useRef, useState } from "react";
import Image from "next/image";
import { ImagePlus, X } from "lucide-react";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { cn } from "@/lib/utils";

const TYPES = ["image/jpeg", "image/png", "image/webp"];

type Props = {
  current: string; // URL of the saved image, or ""
  removed: boolean;
  file: File | null;
  onChange: (file: File | null, removed: boolean) => void;
};

// Only holds the choice; the page uploads it when the form is saved.
export function FileUpload({ current, removed, file, onChange }: Props) {
  const input = useRef<HTMLInputElement>(null);
  const [over, setOver] = useState(false);
  const [preview, setPreview] = useState("");

  useEffect(() => () => { if (preview) URL.revokeObjectURL(preview); }, [preview]);

  function pick(next?: File) {
    if (!next) return;
    if (!TYPES.includes(next.type)) return toast.error("Зөвхөн JPG, PNG, WEBP зураг оруулна.");
    if (next.size > 5 * 1024 * 1024) return toast.error("Зургийн хэмжээ 5MB-аас хэтрэхгүй.");
    setPreview(URL.createObjectURL(next));
    onChange(next, false);
  }

  const src = file ? preview : removed ? "" : current;
  return (
    <div className="space-y-1.5">
      <p className="text-sm font-medium">Зураг</p>
      <div
        onDragOver={(e) => { e.preventDefault(); setOver(true); }}
        onDragLeave={() => setOver(false)}
        onDrop={(e) => { e.preventDefault(); setOver(false); pick(e.dataTransfer.files[0]); }}
        className={cn("relative overflow-hidden rounded-lg border border-dashed", over && "border-ring bg-accent")}
      >
        <button type="button" onClick={() => input.current?.click()} className="flex h-36 w-full flex-col items-center justify-center gap-2 text-sm text-muted-foreground hover:bg-accent">
          {src ? (
            <Image src={src} alt="Сонгосон зураг" fill unoptimized sizes="480px" className="object-contain p-2" />
          ) : (
            <><ImagePlus className="size-6" /><span>Зураг сонгох эсвэл чирж оруулах</span><span className="text-xs">JPG, PNG, WEBP · 5MB хүртэл</span></>
          )}
        </button>
        {src && (
          <Button type="button" variant="secondary" size="icon-sm" aria-label="Зураг хасах" className="absolute top-2 right-2" onClick={() => onChange(null, true)}><X /></Button>
        )}
      </div>
      <input ref={input} type="file" accept={TYPES.join(",")} aria-label="Зургийн файл" className="sr-only" tabIndex={-1} onChange={(e) => { pick(e.target.files?.[0]); e.target.value = ""; }} />
    </div>
  );
}
