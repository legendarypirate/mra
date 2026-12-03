import type { ReactNode } from "react";
import { Inbox, TriangleAlert } from "lucide-react";
import { Button } from "@/components/ui/button";

export function EmptyState({ title, children }: { title: string; children?: ReactNode }) {
  return (
    <div className="flex flex-col items-center gap-3 px-4 py-14 text-center">
      <span className="rounded-full bg-muted p-3 text-muted-foreground"><Inbox className="size-6" /></span>
      <p className="text-sm text-muted-foreground">{title}</p>
      {children}
    </div>
  );
}

export function ErrorState({ message, retry }: { message: string; retry: () => void }) {
  return (
    <div role="alert" className="flex flex-col items-center gap-3 px-4 py-14 text-center">
      <span className="rounded-full bg-tag-red-bg p-3 text-tag-red"><TriangleAlert className="size-6" /></span>
      <p className="text-sm">{message}</p>
      <Button variant="outline" onClick={retry}>Дахин оролдох</Button>
    </div>
  );
}
