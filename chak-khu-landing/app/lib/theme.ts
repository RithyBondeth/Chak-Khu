import { useSyncExternalStore } from "react";
import { THEME_KEY } from "./theme-script";

export type Theme = "light" | "dark";

const listeners = new Set<() => void>();

function saved(): string | null {
  try {
    return localStorage.getItem(THEME_KEY);
  } catch {
    return null;
  }
}

function show(theme: Theme) {
  document.documentElement.dataset.theme = theme;
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  const system = matchMedia("(prefers-color-scheme: light)");
  // Follow the device until the visitor makes a choice.
  const follow = () => {
    if (!saved()) show(system.matches ? "light" : "dark");
  };
  system.addEventListener("change", follow);
  return () => {
    listeners.delete(listener);
    system.removeEventListener("change", follow);
  };
}

export function useTheme(): Theme {
  return useSyncExternalStore(
    subscribe,
    () => (document.documentElement.dataset.theme === "light" ? "light" : "dark"),
    () => "dark",
  );
}

// The color mode being switched to. The page itself changes a moment later.
let next: Theme | null = null;
let latest: ViewTransition | null = null;

/** Switches the colors, opening the new ones in a circle from the button. */
export function toggleTheme(button: HTMLElement) {
  const theme = (next ?? document.documentElement.dataset.theme) === "light" ? "dark" : "light";
  try {
    localStorage.setItem(THEME_KEY, theme);
  } catch {
    // The choice then lasts until the page is closed.
  }
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (calm || !document.startViewTransition) {
    show(theme);
    return;
  }
  const root = document.documentElement;
  const box = button.getBoundingClientRect();
  const x = box.left + box.width / 2;
  const y = box.top + box.height / 2;
  const reach = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
  next = theme;
  root.dataset.switching = "theme";
  const transition = document.startViewTransition(() => show(theme));
  latest = transition;
  transition.ready
    .then(() =>
      root.animate(
        { clipPath: [`circle(0 at ${x}px ${y}px)`, `circle(${reach}px at ${x}px ${y}px)`] },
        { duration: 650, easing: "cubic-bezier(.4,0,.1,1)", pseudoElement: "::view-transition-new(root)" },
      ),
    )
    .catch(() => {});
  transition.finished
    .finally(() => {
      if (latest !== transition) return;
      next = null;
      delete root.dataset.switching;
    })
    .catch(() => {});
}
