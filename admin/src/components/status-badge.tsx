import type { ReactNode } from "react";
import { badgeClass, feeLabel, statusName, type Tone } from "@/lib/labels";
import { cn } from "@/lib/utils";

const tones: Record<Tone, string> = {
  green: "bg-tag-green-bg text-tag-green",
  amber: "bg-tag-amber-bg text-tag-amber",
  red: "bg-tag-red-bg text-tag-red",
  blue: "bg-tag-blue-bg text-tag-blue",
  gray: "bg-tag-gray-bg text-tag-gray",
};

export function Tag({ tone = "gray", children }: { tone?: Tone; children: ReactNode }) {
  return <span className={cn("inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold whitespace-nowrap", tones[tone])}>{children}</span>;
}

export const StatusBadge = ({ status }: { status: string }) => <Tag tone={badgeClass(status)}>{statusName(status)}</Tag>;
export const FeeBadge = ({ status }: { status: string }) => <Tag tone={badgeClass(status)}>{feeLabel(status)}</Tag>;
export const ActiveBadge = ({ active }: { active: boolean }) => (
  <Tag tone={active ? "green" : "gray"}>{active ? "Идэвхтэй" : "Идэвхгүй"}</Tag>
);
