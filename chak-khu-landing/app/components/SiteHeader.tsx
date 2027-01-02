import { useEffect, useRef, useState } from "react";
import type { Copy, Locale } from "../lib/content";
import { setLocale } from "../lib/locale";
import { toggleTheme, useTheme } from "../lib/theme";
import { Iris } from "./art/Iris";

const SECTIONS = ["medicine", "touch", "privacy", "progress", "help"] as const;

export function SiteHeader({ copy, locale }: { copy: Copy; locale: Locale }) {
  const headerRef = useRef<HTMLElement>(null);
  const menuButtonRef = useRef<HTMLButtonElement>(null);
  const [open, setOpen] = useState(false);
  const [current, setCurrent] = useState<string | null>(null);
  const theme = useTheme();
  const other = locale === "en" ? "km" : "en";

  // The bar grows with larger text, so its real height is measured to keep
  // headings below it after a jump.
  useEffect(() => {
    const header = headerRef.current;
    if (!header) return;
    const root = document.documentElement;
    const observer = new ResizeObserver(() => {
      root.style.setProperty("--header-height", `${header.offsetHeight}px`);
    });
    observer.observe(header);
    return () => {
      observer.disconnect();
      root.style.removeProperty("--header-height");
    };
  }, []);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          const { id } = entry.target;
          if (entry.isIntersecting) setCurrent(id);
          else setCurrent((value) => (value === id ? null : value));
        }
      },
      { rootMargin: "-45% 0px -54% 0px" },
    );
    SECTIONS.forEach((id) => {
      const section = document.getElementById(id);
      if (section) observer.observe(section);
    });
    return () => observer.disconnect();
  }, []);

  useEffect(() => {
    if (!open) return;
    const close = (event: KeyboardEvent) => {
      if (event.key !== "Escape") return;
      setOpen(false);
      menuButtonRef.current?.focus();
    };
    document.addEventListener("keydown", close);
    return () => document.removeEventListener("keydown", close);
  }, [open]);

  return (
    <header ref={headerRef} className="site-header">
      <div className="site-header-row">
        <a href="#main-content" className="brand" onClick={() => setOpen(false)}>
          <Iris className="brand-eye" />
          <span>Chak-Khu</span>
          <span lang="km" className="brand-khmer">
            ចក្ខុ
          </span>
        </a>

        <nav aria-label={copy.nav.label} className="site-nav" data-open={open}>
          <ul id="site-menu">
            {SECTIONS.map((id) => (
              <li key={id}>
                <a
                  href={`#${id}`}
                  aria-current={current === id ? "true" : undefined}
                  onClick={() => setOpen(false)}
                >
                  {copy.nav.links[id]}
                </a>
              </li>
            ))}
          </ul>
          <button
            type="button"
            id="theme-toggle"
            className="round-button"
            aria-label={theme === "dark" ? copy.useLight : copy.useDark}
            title={theme === "dark" ? copy.useLight : copy.useDark}
            onClick={(event) => toggleTheme(event.currentTarget)}
          >
            <svg viewBox="0 0 24 24" aria-hidden="true">
              <g className="sun">
                <circle cx="12" cy="12" r="4.5" fill="currentColor" />
                <path d="M12 1.5v3M12 19.5v3M1.5 12h3M19.5 12h3M4.6 4.6l2.1 2.1M17.3 17.3l2.1 2.1M4.6 19.4l2.1-2.1M17.3 6.7l2.1-2.1" stroke="currentColor" strokeWidth="2" strokeLinecap="round" />
              </g>
              <path className="moon" d="M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5z" fill="currentColor" />
            </svg>
          </button>
          <button
            type="button"
            id="language-toggle"
            lang={other}
            className="language"
            onClick={() => setLocale(other)}
          >
            {copy.languageSwitch}
          </button>
          <button
            ref={menuButtonRef}
            type="button"
            className="menu-button"
            aria-expanded={open}
            aria-controls="site-menu"
            onClick={() => setOpen((value) => !value)}
          >
            {open ? copy.nav.close : copy.nav.menu}
          </button>
        </nav>
      </div>
    </header>
  );
}
