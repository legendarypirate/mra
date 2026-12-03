"use client";

import { Pencil, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";

export const EditButton = ({ onClick }: { onClick: () => void }) => (
  <Button variant="ghost" size="icon" aria-label="Засах" title="Засах" onClick={onClick}><Pencil /></Button>
);

export const DeleteButton = ({ onClick }: { onClick: () => void }) => (
  <Button variant="ghost" size="icon" aria-label="Устгах" title="Устгах" className="text-destructive hover:text-destructive" onClick={onClick}><Trash2 /></Button>
);
