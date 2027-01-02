"use client";

import { useEffect } from "react";
import { CONTENT } from "../lib/content";
import { useLocale } from "../lib/locale";
import { Footer, Help } from "./Closing";
import { Gestures } from "./Gestures";
import { Hero } from "./Hero";
import { Medicine } from "./Medicine";
import { Privacy } from "./Privacy";
import { Progress } from "./Progress";
import { ArtSymbols } from "./art/ArtSymbols";
import { SiteHeader } from "./SiteHeader";
import { Touch } from "./Touch";

export function ChakKhuLanding() {
  const locale = useLocale();
  const copy = CONTENT[locale];

  useEffect(() => {
    document.documentElement.lang = locale;
  }, [locale]);

  return (
    <div lang={locale}>
      <a href="#main-content" className="skip-link">
        {copy.skipToContent}
      </a>
      <ArtSymbols />
      <div className="read-progress" aria-hidden="true" />
      <SiteHeader copy={copy} locale={locale} />
      <main>
        <Hero copy={copy.hero} locale={locale} />
        <Medicine copy={copy.medicine} />
        <Touch copy={copy.touch} />
        <Gestures copy={copy.gestures} />
        <Privacy copy={copy.privacy} />
        <Progress copy={copy.progress} />
        <Help copy={copy.help} />
      </main>
      <Footer copy={copy.footer} />
    </div>
  );
}
