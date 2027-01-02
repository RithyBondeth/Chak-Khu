import { useSyncExternalStore } from "react";
import { flushSync } from "react-dom";
import type { Locale } from "./content";

const STORAGE_KEY = "chak-khu-language";
const listeners = new Set<() => void>();
let current: Locale | null = null;

function readLocale(): Locale {
  if (current) return current;
  let saved: string | null = null;
  try {
    saved = localStorage.getItem(STORAGE_KEY);
  } catch {
    // Storage can be blocked. The browser's language is used instead.
  }
  if (saved === "en" || saved === "km") current = saved;
  else current = navigator.language.toLowerCase().startsWith("km") ? "km" : "en";
  return current;
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

/** The saved language, or the browser's. The server always renders English. */
export function useLocale(): Locale {
  return useSyncExternalStore(subscribe, readLocale, () => "en");
}

export function setLocale(locale: Locale) {
  const apply = () => {
    current = locale;
    flushSync(() => listeners.forEach((listener) => listener()));
  };
  try {
    localStorage.setItem(STORAGE_KEY, locale);
  } catch {
    // The choice then lasts until the page is closed.
  }
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (calm || !document.startViewTransition) {
    apply();
    return;
  }
  // Switching again quickly skips the first fade, which is not a problem.
  document.startViewTransition(apply).ready.catch(() => {});
}
