import type { Metadata } from "next";
import { Inter } from "next/font/google";
import { ConfirmProvider } from "@/components/confirm";
import { InlineScript } from "@/components/inline-script";
import { Toaster } from "@/components/ui/sonner";
import "./globals.css";

// cyrillic-ext has the Mongolian letters Ө and Ү
const inter = Inter({ variable: "--font-inter", subsets: ["latin", "cyrillic", "cyrillic-ext"] });

export const metadata: Metadata = {
  title: { default: "MRA Connect · Админ", template: "%s · MRA Connect" },
  description: "Монголын авто замчдын холбооны удирдлагын хэсэг",
  robots: { index: false, follow: false },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html lang="mn" className={`${inter.variable} antialiased`} suppressHydrationWarning>
      <body className="min-h-dvh">
        <InlineScript />
        <ConfirmProvider>{children}</ConfirmProvider>
        <Toaster position="top-center" />
      </body>
    </html>
  );
}
