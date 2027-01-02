import type { Metadata } from "next";
import localFont from "next/font/local";
import { THEME_SCRIPT } from "./lib/theme-script";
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
    "A free, offline app being built to help blind and low-vision people in Cambodia know their money and read medicine labels, in Khmer and English.",
  openGraph: {
    title: "Chak-Khu (ចក្ខុ) — Offline Accessibility Reader",
    description:
      "A free, offline app being built to help blind and low-vision people in Cambodia know their money and read medicine labels.",
    type: "website",
  },
};

export default function RootLayout({ children }: LayoutProps<"/">) {
  return (
    <html
      lang="en"
      data-theme="dark"
      suppressHydrationWarning
      className={`${ubuntu.variable} ${kantumruyPro.variable} antialiased`}
    >
      <head>
        <script dangerouslySetInnerHTML={{ __html: THEME_SCRIPT }} />
      </head>
      <body>
        {children}
      </body>
    </html>
  );
}
