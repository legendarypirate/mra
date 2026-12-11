// Labels and rules ported from admin/reference/MRA_Web_Admin_v12.html. Keep the wording identical.
import type { Due, SportKind } from "./types";

export const ANNUAL_FEE_MNT = 2500000;
export const FEE_YEARS = [2025, 2026, 2027, 2028];
// adminFeeYear's starting value in the HTML
export const DEFAULT_FEE_YEAR = 2027;

// money()
export const money = (n: number) => (n > 0 ? Number(n).toLocaleString("mn-MN") + " ₮" : "Дүн оруулаагүй");

export function feeLabel(x: string) {
  return ({ paid: "Баталгаажсан", pending: "Хянаж байна", unpaid: "Төлөөгүй", unset: "Төлөв тодорхойгүй" } as Record<string, string>)[x] || "Тодорхойгүй";
}

export type Tone = "green" | "amber" | "red" | "blue" | "gray";
export function badgeClass(s: string): Tone {
  return (({
    "demo-open": "amber", open: "green", interest: "blue", upcoming: "amber", closed: "gray", completed: "gray",
    pending: "amber", approved: "green", rejected: "red", paid: "green", unpaid: "red", unset: "gray",
  }) as Record<string, Tone>)[s] || "gray";
}

export function statusName(s: string) {
  return ({
    "demo-open": "Бүртгэл нээлттэй", open: "Бүртгэл нээлттэй", interest: "Сонирхол авах", upcoming: "Тун удахгүй",
    closed: "Бүртгэл хаагдсан", completed: "Дууссан", pending: "Хүлээгдэж буй", approved: "Батлагдсан", rejected: "Татгалзсан",
  } as Record<string, string>)[s] || s;
}

export function catName(c: string) {
  return ({ sport: "Спорт", travel: "Олон улсын аялал", training: "Сургалт", expo: "Үзэсгэлэн", other: "Бусад" } as Record<string, string>)[c] || c;
}

export const sportTypes: { id: SportKind; name: string; emoji: string }[] = [
  { id: "billiards", name: "Биллиард", emoji: "🎱" },
  { id: "darts", name: "Дартс", emoji: "🎯" },
  { id: "basketball", name: "Сагсан бөмбөг", emoji: "🏀" },
  { id: "volleyball", name: "Волейбол", emoji: "🏐" },
];
export const sportById = (id: string | null | undefined) => sportTypes.find((x) => x.id === id);

export const stageShort = (s: string) => ({ zones: "Зон", quarter: "1/4", semi: "1/2", final: "Финал" } as Record<string, string>)[s] || s;

// validPayDate()
export function validPayDate(x: unknown): string {
  if (typeof x !== "string") return "";
  const v = x.trim().replace(/\./g, "-");
  if (!/^\d{4}-\d{2}-\d{2}$/.test(v)) return "";
  const [y, m, d] = v.split("-").map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  return dt.getUTCFullYear() === y && dt.getUTCMonth() === m - 1 && dt.getUTCDate() === d ? v : "";
}

// nextDueFromPaid()
export function nextDueFromPaid(date: string): string {
  const v = validPayDate(date);
  if (!v) return "";
  const [year, month, day] = v.split("-").map(Number);
  const nextYear = year + 1;
  const daysInMonth = new Date(Date.UTC(nextYear, month, 0)).getUTCDate();
  return `${String(nextYear).padStart(4, "0")}-${String(month).padStart(2, "0")}-${String(Math.min(day, daysInMonth)).padStart(2, "0")}`;
}

// paidDateOf()
const paidDateOf = (d: Pick<Due, "paidDate" | "reference">) =>
  validPayDate(d.paidDate) || validPayDate(d.reference?.match(/\b\d{4}[.\-]\d{2}[.\-]\d{2}\b/)?.[0] || "");

// dueSummary(c).next — dues: every year's record of one company
export function nextDueText(dues: Due[]): string {
  const paid = dues
    .filter((d) => d.status === "paid")
    .map((d) => ({ year: d.year, date: paidDateOf(d) }))
    .sort((a, b) => b.date.localeCompare(a.date) || b.year - a.year);
  const last = paid[0];
  return last?.date ? nextDueFromPaid(last.date) : last ? "Төлсөн огноо бүртгээгүй" : "Тов хараахан үүсээгүй";
}
