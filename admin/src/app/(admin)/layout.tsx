import { Suspense } from "react";
import { Shell } from "@/components/shell";

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  // Suspense: pages read filters from the URL with useSearchParams
  return (
    <Shell>
      <Suspense>{children}</Suspense>
    </Shell>
  );
}
