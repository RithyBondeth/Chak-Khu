# Chak-Khu project website

The landing page for Chak-Khu (ចក្ខុ), built with Next.js and Tailwind CSS. It is a single static page in English and Khmer. Visitors can try a demonstration of the banknote reader with drawn notes, follow how a medicine label will be read, and play the app's vibration patterns. It has light and dark modes, and remembers the chosen language and colors.

## Structure

| Path | Purpose |
| --- | --- |
| `app/lib/content.ts` | All page text, in English and Khmer, with the vibration timings and size targets |
| `app/lib/` | Language and color choices, sound and vibration, speech, and links |
| `app/components/` | One file for each part of the page, put together in `ChakKhuLanding.tsx` |
| `app/components/art/` | Every illustration, drawn in code. Pictures used more than once are in `ArtSymbols.tsx` |
| `app/layout.tsx` | Fonts and page metadata |
| `app/globals.css` | Colors, layout, and all motion |
| `app/fonts/` | Bundled Ubuntu and Kantumruy Pro fonts |

Edit both languages in `content.ts` when changing text. Keep the status line and progress section in step with what the mobile app can actually do.

Motion must stay optional: put every animation inside the `prefers-reduced-motion: no-preference` block, and let it end by itself. Draw invented banknotes marked as samples; never copy real ones.

Each color in `globals.css` has a dark value and a light value. Check both modes after changing one.

## Run locally

Requires Node.js 20.19+, 22.13+, or 24 and later.

```bash
npm ci
npm run dev
```

Open `http://localhost:3000`.

## Check and build

```bash
npm run lint
npm run build
```

The [repository README](../README.md) covers the whole project and the mobile app's current status.
