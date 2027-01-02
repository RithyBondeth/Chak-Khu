"use client";

import { useEffect, useRef, useState } from "react";
import { CONTENT, type HapticPatternItem, type Locale } from "../lib/content";

const REPO_URL = "https://github.com/RithyBondeth/Chak-Khu";
const SPEC_URL =
  "https://github.com/RithyBondeth/Chak-Khu/blob/main/docs/Chak-Khu-Technical-Specification.pdf";

const ACCENT_CLASSES: Record<HapticPatternItem["accent"], string> = {
  focus: "text-[#FFD60A] border-[#FFD60A]",
  khr: "text-[#38BDF8] border-[#38BDF8]",
  usd: "text-[#4ADE80] border-[#4ADE80]",
  alert: "text-[#FF453A] border-[#FF453A]",
};

export function ChakKhuLanding() {
  const [locale, setLocale] = useState<Locale>("en");
  const [selectedPatternId, setSelectedPatternId] = useState<string>("small-khr");
  const [liveStatus, setLiveStatus] = useState<string>("");

  const headerRef = useRef<HTMLElement>(null);

  const copy = CONTENT[locale];

  useEffect(() => {
    document.documentElement.lang = locale;
  }, [locale]);

  // The menu bar wraps onto more rows with narrow screens, longer words, or
  // larger text, so its real height is measured to keep headings below it.
  useEffect(() => {
    const header = headerRef.current;
    if (!header) return;
    const root = document.documentElement;
    const observer = new ResizeObserver(() => {
      root.style.setProperty("--ck-header-height", `${header.offsetHeight}px`);
    });
    observer.observe(header);
    return () => {
      observer.disconnect();
      root.style.removeProperty("--ck-header-height");
    };
  }, []);

  const toggleLocale = () => {
    setLocale((prev) => (prev === "en" ? "km" : "en"));
  };

  const handleSelectPattern = (item: HapticPatternItem) => {
    setSelectedPatternId(item.id);
    const patternText = `[${item.timingsMs.join(", ")}] ms`;
    const canVibrate =
      typeof navigator !== "undefined" &&
      typeof navigator.vibrate === "function";

    if (canVibrate) {
      navigator.vibrate(item.timingsMs);
      setLiveStatus(
        `${copy.accessibility.hapticsVibratedPrefix} ${item.event} — ${item.tactile} (${patternText}).`,
      );
    } else {
      setLiveStatus(
        `${copy.accessibility.hapticsSimulatedPrefix} ${item.event} — ${item.tactile} (${patternText}).`,
      );
    }
  };

  return (
    <div lang={locale} className="min-h-screen bg-black text-white flex flex-col">
      <a href="#main-content" className="skip-link">
        {copy.skipToContent}
      </a>

      <header
        ref={headerRef}
        className="sticky top-0 z-40 bg-black/95 border-b-2 border-[#3A3A3A]"
      >
        <div className="mx-auto max-w-6xl px-5 sm:px-8 py-4 flex flex-wrap items-center justify-between gap-4">
          <a
            href="#main-content"
            className="inline-flex items-baseline gap-2.5 text-white no-underline min-h-12 items-center"
          >
            <span className="text-2xl font-bold tracking-tight">Chak-Khu</span>
            <span lang="km" className="text-xl font-bold text-[#FFD60A]">
              ចក្ខុ
            </span>
          </a>

          <nav aria-label={copy.navLabel} className="flex flex-wrap items-center gap-2 sm:gap-3">
            <ul className="flex flex-wrap items-center gap-1 sm:gap-2 list-none m-0 p-0">
              <li>
                <a
                  href="#features"
                  className="inline-flex items-center min-h-12 px-3 rounded-lg text-base font-medium text-[#E2E8F0] hover:text-[#FFD60A] transition-colors"
                >
                  {copy.nav.features}
                </a>
              </li>
              <li>
                <a
                  href="#accessibility"
                  className="inline-flex items-center min-h-12 px-3 rounded-lg text-base font-medium text-[#E2E8F0] hover:text-[#FFD60A] transition-colors"
                >
                  {copy.nav.accessibility}
                </a>
              </li>
              <li>
                <a
                  href="#architecture"
                  className="inline-flex items-center min-h-12 px-3 rounded-lg text-base font-medium text-[#E2E8F0] hover:text-[#FFD60A] transition-colors"
                >
                  {copy.nav.architecture}
                </a>
              </li>
              <li>
                <a
                  href="#roadmap"
                  className="inline-flex items-center min-h-12 px-3 rounded-lg text-base font-medium text-[#E2E8F0] hover:text-[#FFD60A] transition-colors"
                >
                  {copy.nav.roadmap}
                </a>
              </li>
            </ul>

            <button
              type="button"
              id="language-toggle"
              onClick={toggleLocale}
              className="inline-flex items-center justify-center min-h-12 px-4 rounded-xl border-2 border-[#FFD60A] bg-[#141414] text-[#FFD60A] font-bold text-base hover:bg-[#FFD60A] hover:text-black transition-colors cursor-pointer"
            >
              {copy.langSwitchLabel}
            </button>
          </nav>
        </div>
      </header>

      <main className="flex-1">
        {/* Hero */}
        <section className="mx-auto max-w-6xl px-5 sm:px-8 pt-14 pb-16 sm:pt-20 sm:pb-24">
          <p className="text-sm sm:text-base font-bold tracking-wider uppercase text-[#38BDF8] mb-5">
            {copy.hero.eyebrow}
          </p>
          <h1
            id="main-content"
            tabIndex={-1}
            className="text-4xl sm:text-5xl lg:text-6xl font-bold tracking-tight text-white max-w-4xl leading-[1.2] mb-6"
          >
            {copy.hero.title}
          </h1>
          <p className="text-xl sm:text-2xl text-[#E2E8F0] max-w-3xl leading-relaxed mb-10">
            {copy.hero.lead}
          </p>

          <div className="flex flex-wrap items-center gap-4 mb-12">
            <a
              id="hero-github-cta"
              href={REPO_URL}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center justify-center min-h-14 px-7 rounded-2xl bg-[#FFD60A] text-black text-lg font-bold hover:bg-[#ffe14d] transition-colors"
            >
              {copy.hero.primaryCta}
            </a>
            <a
              href="#accessibility"
              className="inline-flex items-center justify-center min-h-14 px-7 rounded-2xl bg-[#141414] border-2 border-[#3A3A3A] text-white text-lg font-bold hover:border-[#FFD60A] transition-colors"
            >
              {copy.hero.secondaryCta}
            </a>
          </div>

          <aside className="ck-card p-6 sm:p-7 max-w-4xl">
            <p className="text-sm font-bold uppercase tracking-wider text-[#FFD60A] mb-2">
              {copy.hero.statusBannerTitle}
            </p>
            <p className="text-base sm:text-lg text-[#E2E8F0] m-0">
              {copy.hero.statusBannerBody}
            </p>
          </aside>
        </section>

        {/* Core Design Guarantees */}
        <section className="border-t-2 border-[#3A3A3A] bg-[#0a0a0a]">
          <div className="mx-auto max-w-6xl px-5 sm:px-8 py-16 sm:py-20">
            <h2 className="text-2xl sm:text-3xl font-bold text-white mb-10">
              {copy.principles.heading}
            </h2>
            <ul className="grid grid-cols-1 md:grid-cols-3 gap-6 list-none m-0 p-0">
              {copy.principles.items.map((item) => (
                <li key={item.title} className="ck-card p-6 sm:p-7 flex flex-col">
                  <p className="text-3xl sm:text-4xl font-bold text-[#FFD60A] mb-3">
                    {item.metric}
                  </p>
                  <h3 className="text-xl font-bold text-white mb-3">
                    {item.title}
                  </h3>
                  <p className="text-base sm:text-lg text-[#E2E8F0] m-0">
                    {item.detail}
                  </p>
                </li>
              ))}
            </ul>
          </div>
        </section>

        {/* Core Capabilities */}
        <section id="features" className="border-t-2 border-[#3A3A3A]">
          <div className="mx-auto max-w-6xl px-5 sm:px-8 py-16 sm:py-20">
            <h2 className="text-3xl sm:text-4xl font-bold text-white mb-4">
              {copy.features.heading}
            </h2>
            <p className="text-lg sm:text-xl text-[#E2E8F0] max-w-3xl mb-12">
              {copy.features.intro}
            </p>

            <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
              <article className="ck-card p-7 sm:p-8 flex flex-col">
                <p className="text-sm font-bold tracking-wider uppercase text-[#38BDF8] mb-3">
                  {copy.features.currency.tag}
                </p>
                <h3 className="text-2xl font-bold text-white mb-4">
                  {copy.features.currency.title}
                </h3>
                <p className="text-lg text-[#E2E8F0] mb-6">
                  {copy.features.currency.summary}
                </p>
                <ul className="space-y-3 text-base sm:text-lg text-[#E2E8F0] pl-5 m-0">
                  {copy.features.currency.bullets.map((bullet) => (
                    <li key={bullet}>{bullet}</li>
                  ))}
                </ul>
              </article>

              <article className="ck-card p-7 sm:p-8 flex flex-col">
                <p className="text-sm font-bold tracking-wider uppercase text-[#4ADE80] mb-3">
                  {copy.features.medicine.tag}
                </p>
                <h3 className="text-2xl font-bold text-white mb-4">
                  {copy.features.medicine.title}
                </h3>
                <p className="text-lg text-[#E2E8F0] mb-6">
                  {copy.features.medicine.summary}
                </p>
                <ul className="space-y-3 text-base sm:text-lg text-[#E2E8F0] pl-5 m-0">
                  {copy.features.medicine.bullets.map((bullet) => (
                    <li key={bullet}>{bullet}</li>
                  ))}
                </ul>
              </article>
            </div>
          </div>
        </section>

        {/* Blind-First Ergonomics & Interactive Haptic Dictionary */}
        <section
          id="accessibility"
          className="border-t-2 border-[#3A3A3A] bg-[#0a0a0a]"
        >
          <div className="mx-auto max-w-6xl px-5 sm:px-8 py-16 sm:py-20">
            <h2 className="text-3xl sm:text-4xl font-bold text-white mb-4">
              {copy.accessibility.heading}
            </h2>
            <p className="text-lg sm:text-xl text-[#E2E8F0] max-w-3xl mb-12">
              {copy.accessibility.intro}
            </p>

            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
              {/* Gesture Map */}
              <div className="lg:col-span-5 ck-card p-7">
                <h3 className="text-2xl font-bold text-white mb-6">
                  {copy.accessibility.gesturesTitle}
                </h3>
                <dl className="space-y-5 m-0">
                  {copy.accessibility.gestures.map((item) => (
                    <div
                      key={item.gesture}
                      className="pb-4 border-b border-[#3A3A3A] last:border-b-0 last:pb-0"
                    >
                      <dt className="text-lg font-bold text-[#FFD60A] mb-1">
                        {item.gesture}
                      </dt>
                      <dd className="text-base sm:text-lg text-[#E2E8F0] m-0">
                        {item.action}
                      </dd>
                    </div>
                  ))}
                </dl>
              </div>

              {/* Interactive Haptic Dictionary */}
              <div className="lg:col-span-7 ck-card p-7">
                <h3 className="text-2xl font-bold text-white mb-2">
                  {copy.accessibility.hapticsTitle}
                </h3>
                <p className="text-base sm:text-lg text-[#E2E8F0] mb-6">
                  {copy.accessibility.hapticsHint}
                </p>

                <div className="grid grid-cols-1 sm:grid-cols-2 gap-4 mb-5">
                  {copy.accessibility.patterns.map((pattern) => {
                    const isSelected = selectedPatternId === pattern.id;
                    const accentStyle = ACCENT_CLASSES[pattern.accent];
                    return (
                      <button
                        key={pattern.id}
                        type="button"
                        aria-pressed={isSelected}
                        onClick={() => handleSelectPattern(pattern)}
                        className={`text-left p-4 rounded-2xl border-2 min-h-24 transition-colors cursor-pointer ${
                          isSelected
                            ? `bg-[#1c1c1c] ${accentStyle}`
                            : "bg-black border-[#3A3A3A] hover:border-[#FFD60A]"
                        }`}
                      >
                        <div className="flex items-center justify-between gap-2 mb-1">
                          <span className="text-lg font-bold text-white">
                            {pattern.event}
                          </span>
                          <span
                            className={`text-xs font-bold uppercase tracking-wider px-2 py-0.5 rounded border ${accentStyle}`}
                          >
                            {pattern.tactile}
                          </span>
                        </div>
                        <p className="text-sm sm:text-base text-[#E2E8F0] mb-2">
                          {pattern.meaning}
                        </p>
                        <code className="text-sm text-[#FFD60A]">
                          [{pattern.timingsMs.join(", ")}] ms
                        </code>
                      </button>
                    );
                  })}
                </div>

                <p
                  aria-live="polite"
                  className="min-h-7 text-base font-medium text-[#FFD60A] m-0"
                >
                  {liveStatus}
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Architecture & Size Budget Table */}
        <section id="architecture" className="border-t-2 border-[#3A3A3A]">
          <div className="mx-auto max-w-6xl px-5 sm:px-8 py-16 sm:py-20">
            <h2 className="text-3xl sm:text-4xl font-bold text-white mb-4">
              {copy.architecture.heading}
            </h2>
            <p className="text-lg sm:text-xl text-[#E2E8F0] max-w-3xl mb-10">
              {copy.architecture.intro}
            </p>

            <div className="overflow-x-auto ck-card">
              <table className="w-full text-left border-collapse">
                <caption className="sr-only">
                  {copy.architecture.tableCaption}
                </caption>
                <thead>
                  <tr className="border-b-2 border-[#3A3A3A] bg-[#1c1c1c]">
                    {copy.architecture.columns.map((col) => (
                      <th
                        key={col}
                        scope="col"
                        className="py-4 px-5 text-base font-bold text-[#FFD60A]"
                      >
                        {col}
                      </th>
                    ))}
                  </tr>
                </thead>
                <tbody>
                  {copy.architecture.rows.map(([component, tech, budget]) => (
                    <tr
                      key={component}
                      className="border-b border-[#3A3A3A] last:border-b-0"
                    >
                      <th
                        scope="row"
                        className="py-4 px-5 text-base sm:text-lg font-bold text-white align-top"
                      >
                        {component}
                      </th>
                      <td className="py-4 px-5 text-base sm:text-lg text-[#E2E8F0] align-top">
                        {tech}
                      </td>
                      <td className="py-4 px-5 text-base sm:text-lg font-bold text-[#4ADE80] whitespace-nowrap align-top">
                        {budget}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </section>

        {/* Roadmap */}
        <section
          id="roadmap"
          className="border-t-2 border-[#3A3A3A] bg-[#0a0a0a]"
        >
          <div className="mx-auto max-w-6xl px-5 sm:px-8 py-16 sm:py-20">
            <h2 className="text-3xl sm:text-4xl font-bold text-white mb-4">
              {copy.roadmap.heading}
            </h2>
            <p className="text-lg sm:text-xl text-[#E2E8F0] max-w-3xl mb-10">
              {copy.roadmap.intro}
            </p>

            <ol className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 list-none m-0 p-0">
              {copy.roadmap.phases.map((item) => {
                const isFoundation = item.status === "foundation";
                return (
                  <li key={item.phase} className="ck-card p-6 flex flex-col">
                    <div className="flex items-center justify-between gap-2 mb-3">
                      <span className="text-sm font-bold uppercase tracking-wider text-[#38BDF8]">
                        {item.phase}
                      </span>
                      <span
                        className={`text-xs font-bold uppercase tracking-wider px-2.5 py-1 rounded-full border ${
                          isFoundation
                            ? "border-[#4ADE80] text-[#4ADE80]"
                            : "border-[#FFD60A] text-[#FFD60A]"
                        }`}
                      >
                        {item.statusLabel}
                      </span>
                    </div>
                    <h3 className="text-xl font-bold text-white mb-2">
                      {item.title}
                    </h3>
                    <p className="text-base text-[#E2E8F0] m-0">
                      {item.summary}
                    </p>
                  </li>
                );
              })}
            </ol>
          </div>
        </section>
      </main>

      <footer className="border-t-2 border-[#3A3A3A] bg-black">
        <div className="mx-auto max-w-6xl px-5 sm:px-8 py-12 space-y-8">
          <div className="ck-card p-6 border-[#FF453A]">
            <h2 className="text-lg font-bold text-[#FF453A] mb-2">
              {copy.footer.disclaimerTitle}
            </h2>
            <p className="text-base text-[#E2E8F0] m-0">
              {copy.footer.disclaimerBody}
            </p>
          </div>

          <div className="flex flex-wrap items-center justify-between gap-4 text-base text-[#E2E8F0]">
            <p className="m-0">{copy.footer.openSourceNote}</p>
            <div className="flex flex-wrap items-center gap-6">
              <a
                href={REPO_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="text-[#FFD60A] font-bold underline underline-offset-4 hover:text-white"
              >
                {copy.footer.repoLink}
              </a>
              <a
                href={SPEC_URL}
                target="_blank"
                rel="noopener noreferrer"
                className="text-[#38BDF8] font-bold underline underline-offset-4 hover:text-white"
              >
                {copy.footer.specLink}
              </a>
            </div>
          </div>
        </div>
      </footer>
    </div>
  );
}
