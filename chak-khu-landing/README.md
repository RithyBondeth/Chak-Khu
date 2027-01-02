# Chak-Khu project website

The landing page for Chak-Khu (ចក្ខុ), built with Next.js and Tailwind CSS. It is a single static page in English and Khmer that describes the project, its accessibility design, technical targets, and roadmap. It includes a preview of the app's haptic patterns, which vibrates in browsers that support it.

## Structure

| Path | Purpose |
| --- | --- |
| `app/lib/content.ts` | All page text, in English and Khmer |
| `app/components/ChakKhuLanding.tsx` | Page layout, language switch, and haptic preview |
| `app/layout.tsx` | Fonts and page metadata |
| `app/globals.css` | Colors, focus styles, and shared styles |
| `app/fonts/` | Bundled Ubuntu and Kantumruy Pro fonts |

Edit both languages in `content.ts` when changing text. Keep the status banner and roadmap in step with what the mobile app can actually do.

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
