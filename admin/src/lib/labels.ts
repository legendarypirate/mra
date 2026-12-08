// Same wording as app/lib/models.dart in the Flutter app.
import { format, isValid, parseISO } from "date-fns";

export type Option = { value: string; label: string };
const options = (map: Record<string, string>): Option[] =>
  Object.entries(map).map(([value, label]) => ({ value, label }));

// statusName()
const EVENT_STATUS = {
  "demo-open": "Демо бүртгэл",
  open: "Бүртгэл нээлттэй",
  interest: "Сонирхол авах",
  upcoming: "Тун удахгүй",
  closed: "Бүртгэл хаагдсан",
  completed: "Дууссан",
};
const REG_STATUS = { pending: "Хүлээгдэж буй", approved: "Батлагдсан", rejected: "Татгалзсан" };
// feeLabel()
const FEE = { unset: "Дүн оруулаагүй", unpaid: "Төлөөгүй", pending: "Хянаж байна", paid: "Баталгаажсан" };
// catName()
const CATEGORY = { sport: "Спорт", travel: "Олон улсын аялал", training: "Сургалт", expo: "Үзэсгэлэн", other: "Бусад" };
const SPORT = { billiards: "Биллиард", darts: "Дартс", basketball: "Сагсан бөмбөг", volleyball: "Волейбол" };
const STAGE = { zones: "Зон", quarter: "Шөвгийн 8", semi: "Хагас шигшээ", final: "Финал" };
const AUDIENCE = { public: "Нийтэд", hr: "Зөвхөн HR" };
const ROLE = { superadmin: "Супер админ", staff: "Ажилтан" };

const lookup = (map: Record<string, string>) => (key: string | null | undefined) => (key ? (map[key] ?? key) : "");

export const statusName = lookup({ ...EVENT_STATUS, ...REG_STATUS });
export const feeLabel = lookup(FEE);
export const catName = lookup(CATEGORY);
export const sportName = lookup(SPORT);
export const stageName = lookup(STAGE);
export const audienceName = lookup(AUDIENCE);
export const roleName = lookup(ROLE);

export const eventStatusOptions = options(EVENT_STATUS);
export const regStatusOptions = options(REG_STATUS);
export const feeOptions = options(FEE);
export const categoryOptions = options(CATEGORY);
export const sportOptions = options(SPORT);
export const stageOptions = options(STAGE);
export const audienceOptions = options(AUDIENCE);
export const roleOptions = options(ROLE);

export type Tone = "green" | "amber" | "red" | "blue" | "gray";

// badgeClass()
export function badgeClass(status: string): Tone {
  switch (status) {
    case "demo-open":
    case "upcoming":
    case "pending":
      return "amber";
    case "open":
    case "approved":
    case "paid":
      return "green";
    case "interest":
      return "blue";
    case "rejected":
    case "unpaid":
      return "red";
    default:
      return "gray";
  }
}

const group = (n: number) => String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ",");
export const moneyTotal = (n: number) => `${group(n)} ₮`;
// money()
export const money = (n: number) => (n <= 0 ? "Дүн оруулаагүй" : moneyTotal(n));

export function dateTime(iso: string) {
  const d = parseISO(iso);
  return isValid(d) ? format(d, "yyyy.MM.dd HH:mm") : iso;
}

export const thisYear = new Date().getFullYear();
export const years = Array.from({ length: thisYear + 2 - 2024 }, (_, i) => thisYear + 1 - i);
export const yearOptions: Option[] = years.map((y) => ({ value: String(y), label: `${y} он` }));
