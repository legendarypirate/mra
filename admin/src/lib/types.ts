export type Page<T> = { items: T[]; total: number; page: number; limit: number; pages: number };

export type Admin = {
  id: number; name: string; username: string; role: "superadmin" | "staff"; active: boolean; createdAt: string;
};

export type DueStatus = "unset" | "unpaid" | "pending" | "paid";
export type Due = {
  id: number | null; companyId: number; year: number; amount: number; status: DueStatus;
  reference: string; paidDate: string; dueDate: string;
  company?: { id: number; name: string; username: string };
};

export type Company = {
  id: number; name: string; username: string; contact: string; email: string; active: boolean; createdAt: string;
};

export type EventCategory = "sport" | "travel" | "training" | "expo" | "other";
export type EventStatus = "demo-open" | "open" | "interest" | "upcoming" | "closed" | "completed";
export type MraEvent = {
  id: number; code: string | null; title: string; subtitle: string; category: EventCategory; kind: string;
  theme: string; emoji: string; date: string; venue: string; status: EventStatus; summary: string; details: string;
  requirements: string; source: string; image: string; demo: boolean; requiresDues: boolean; sortOrder: number;
};

export type RegStatus = "pending" | "approved" | "rejected";
export type SportKind = "billiards" | "darts" | "basketball" | "volleyball";
export type Registration = {
  id: number; eventId: number; companyId: number; status: RegStatus; teamName: string; gender: string;
  captain: string; phone: string; note: string; players: { name: string; sub: string }[];
  sportKind: SportKind | null; sportYear: number | null; adminNote: string; createdAt: string;
  company: { id: number; name: string; username: string; contact: string; email: string } | null;
  event: { id: number; code: string | null; title: string; category: EventCategory; kind: string; status: EventStatus } | null;
};

export type Notice = {
  id: number; title: string; body: string; date: string; audience: "public" | "members"; official: boolean; published: boolean;
};

export type SportInfo = { id: number | null; sportKind: SportKind; year: number; status: EventStatus; date: string; venue: string };
export type MatchStage = "zones" | "quarter" | "semi" | "final";
export type SportMatch = {
  id: number; sportKind: SportKind; year: number; stage: MatchStage; zone: string;
  teamARegId: number | null; teamBRegId: number | null;
  teamA: string; teamB: string; scoreA: number; scoreB: number; when: string;
};

export type Dashboard = {
  year: number; companies: number; events: number; openEvents: number; pendingRegistrations: number; pendingReceipts: number;
  paidCount: number; duesCollected: number; unpaid: { companyId: number; name: string; amount: number; dueDate: string }[];
};
