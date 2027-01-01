import type { Metadata } from "next";
import localFont from "next/font/local";
import "./globals.css";

const ubuntu = localFont({
  variable: "--font-ubuntu",
  display: "swap",
  src: [
    { path: "./fonts/Ubuntu-Regular.ttf", weight: "400", style: "normal" },
    { path: "./fonts/Ubuntu-Medium.ttf", weight: "500", style: "normal" },
    { path: "./fonts/Ubuntu-Bold.ttf", weight: "700", style: "normal" },
  ],
});

const kantumruyPro = localFont({
  variable: "--font-kantumruy",
  display: "swap",
  src: [
    {
      path: "./fonts/KantumruyPro-Variable.ttf",
      weight: "100 700",
      style: "normal",
    },
  ],
});

export const metadata: Metadata = {
  title: "Chak-Khu (ចក្ខុ) — Offline Currency & Medicine Reader for Cambodia",
  description:
    "100% offline, open-source, blind-first mobile accessibility reader for Cambodian Riel (KHR), US Dollars (USD), and Khmer/English medicine labels.",
  openGraph: {
    title: "Chak-Khu (ចក្ខុ) — Offline Accessibility Reader",
    description:
      "Zero-cloud, Khmer-first mobile reader for banknotes and medicine labels engineered for budget Android and iOS devices.",
    type: "website",
  },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html
      lang="en"
      className={`${ubuntu.variable} ${kantumruyPro.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col bg-black text-white">
        {children}
      </body>
    </html>
  );
}
