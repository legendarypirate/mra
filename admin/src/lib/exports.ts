"use client";

// export-reg / export-company / export-fees / export-backup from the reference HTML, made by the server
import { download } from "./api";
import { errorText } from "./hooks";
import { toast } from "./toast";

const save = (path: string, filename: string) => download(path, filename).catch((e) => toast(errorText(e)));

export const exportRegistrations = () => save("/registrations/export", "mra-event-registrations.csv");
// The HTML exported the 2026 dues with the company list
export const exportCompanies = () => save("/companies/export?year=2026", "mra-companies.csv");
export const exportFees = (year: number) => save(`/dues/export?year=${year}`, `mra-dues-${year}.csv`);
// Superadmin only on the server
export const exportBackup = () => save("/backup", "mra-backup.json");
