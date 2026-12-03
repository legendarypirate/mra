"use client";

import { themeScript } from "@/lib/theme";

// Pattern from the Next.js guide "preventing flash before hydration".
export function InlineScript() {
  return (
    <script
      type={typeof window === "undefined" ? "text/javascript" : "text/plain"}
      suppressHydrationWarning
      dangerouslySetInnerHTML={{ __html: themeScript }}
    />
  );
}
