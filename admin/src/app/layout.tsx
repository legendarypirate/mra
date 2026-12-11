import type { Metadata, Viewport } from "next";
import { IconSprite } from "@/components/icon";
import { Toaster } from "@/lib/toast";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "MRA Web Admin — Монголын авто замчдын холбоо | MRA Connect", template: "%s · MRA Web Admin" },
  description: "Монголын авто замчдын холбооны удирдлагын систем",
  robots: { index: false, follow: false },
};

export const viewport: Viewport = { themeColor: "#102443", viewportFit: "cover" };

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="mn">
      <body>
        <IconSprite />
        {children}
        <Toaster />
      </body>
    </html>
  );
}
