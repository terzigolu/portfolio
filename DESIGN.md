---
version: alpha
name: Terminal Amber
description: Visual identity for yusufterzioglu.com, the personal site of Yusuf Terzioğlu. Mirrors the GitHub profile README (terzigolu/terzigolu) as a web page.
colors:
  primary: "#f5a524"
  primary-hover: "#ffb84a"
  on-primary: "#141210"
  background: "#0b0c0f"
  background-raised: "#111318"
  surface: "#15171d"
  border: "#24272f"
  border-strong: "#363a44"
  text: "#eef0f3"
  text-muted: "#a3a9b2"
  text-subtle: "#8a909a"
  accent-text: "#f5a524"
  light-background: "#f7f6f3"
  light-surface: "#ffffff"
  light-border: "#e3e0da"
  light-text: "#15171c"
  light-text-muted: "#4f555e"
  light-text-subtle: "#5f656e"
  light-accent-text: "#9a5700"
typography:
  display:
    fontFamily: ui-sans-serif, -apple-system, Segoe UI, Roboto, sans-serif
    fontSize: 88px
    fontWeight: 650
    lineHeight: 0.98
    letterSpacing: -0.045em
  headline:
    fontFamily: ui-sans-serif, -apple-system, Segoe UI, Roboto, sans-serif
    fontSize: 42px
    fontWeight: 620
    lineHeight: 1.1
    letterSpacing: -0.03em
  lead:
    fontFamily: ui-sans-serif, -apple-system, Segoe UI, Roboto, sans-serif
    fontSize: 26px
    fontWeight: 400
    lineHeight: 1.35
    letterSpacing: -0.015em
  title:
    fontFamily: ui-sans-serif, -apple-system, Segoe UI, Roboto, sans-serif
    fontSize: 19px
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: -0.015em
  body:
    fontFamily: ui-sans-serif, -apple-system, Segoe UI, Roboto, sans-serif
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.6
  path:
    fontFamily: ui-monospace, SF Mono, JetBrains Mono, Menlo, monospace
    fontSize: 13.5px
    fontWeight: 400
    lineHeight: 1.4
    letterSpacing: 0.02em
  meta:
    fontFamily: ui-monospace, SF Mono, JetBrains Mono, Menlo, monospace
    fontSize: 12.5px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: 0.01em
rounded:
  sm: 6px
  md: 10px
  lg: 14px
  full: 999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  2xl: 48px
  3xl: 64px
  shell: 1160px
  header: 64px
components:
  page:
    backgroundColor: "{colors.background}"
    textColor: "{colors.text}"
    typography: "{typography.body}"
  page-light:
    backgroundColor: "{colors.light-background}"
    textColor: "{colors.light-text}"
  section-path:
    textColor: "{colors.accent-text}"
    typography: "{typography.path}"
  section-path-light:
    backgroundColor: "{colors.light-background}"
    textColor: "{colors.light-accent-text}"
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.md}"
    padding: 18px
    height: 44px
  button-primary-hover:
    backgroundColor: "{colors.primary-hover}"
    textColor: "{colors.on-primary}"
  button-secondary:
    backgroundColor: "{colors.background}"
    textColor: "{colors.text}"
    rounded: "{rounded.md}"
    padding: 18px
    height: 44px
  card-raised:
    backgroundColor: "{colors.background-raised}"
    textColor: "{colors.text-muted}"
    rounded: "{rounded.lg}"
    padding: 24px
  screenshot-frame:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
  meta-text:
    backgroundColor: "{colors.background}"
    textColor: "{colors.text-subtle}"
    typography: "{typography.meta}"
  meta-text-light:
    backgroundColor: "{colors.light-surface}"
    textColor: "{colors.light-text-subtle}"
  muted-text-light:
    backgroundColor: "{colors.light-background}"
    textColor: "{colors.light-text-muted}"
  divider:
    backgroundColor: "{colors.border}"
  divider-strong:
    backgroundColor: "{colors.border-strong}"
  divider-light:
    backgroundColor: "{colors.light-border}"
---

# Terminal Amber

## Overview

The site is the web edition of Yusuf's GitHub profile README: same facts, same voice, same dark-and-amber identity, but laid out as a calm, editorial page instead of a stack of tables. It should read like a well-kept terminal session: precise, quiet, a little warm.

Content order is fixed and mirrors the README: hero, Currently (Turna), Building, Shipped, Open source, Experience, Stack, Contact. Copy is one line per item. Nothing is inflated: no titles like "AI Software Architect", no traffic or comment counts, no testimonials.

The signature element is the agent graph from `header.svg` (orchestrator, plan, build, verify, review, shared memory) with the prompt `claude --team minions --memory ramorie`. It appears once, in the hero, and on the OG image.

## Colors

- **Amber (#f5a524)** is the only accent. It marks paths (`~/building`), the primary button, hover states, the orchestrator node and memory node. Never use it for body text blocks or large fills beyond the primary button.
- **Ink (#0b0c0f)** is the default dark background, a neutral near-black with a hint of blue, close to GitHub dark so the README and the site feel like one family.
- **Text** uses three steps: `text` for headings and names, `text-muted` for descriptions, `text-subtle` for mono metadata. All three pass WCAG AA on every dark surface (17.1, 8.3, 6.1 on background).
- **Light theme** is warm paper (#f7f6f3) with white surfaces. Amber stays as a fill, but amber as text switches to **#9a5700** (5.2:1 on paper) because #f5a524 fails on light backgrounds.
- Dark is the default. Light is opt-in through the header toggle and is remembered in `localStorage` under `yt-theme`.

## Typography

- System fonts only (no font CDN, no web font files), so first paint never waits on a network font.
- Sans for names, headings and prose; tight negative tracking on display sizes.
- Mono for paths (`~/shipped`), dates, domains, stack lines, tags and the prompt. Never set paragraphs in mono.
- Scale is fluid with `clamp()`: display 44–88px, headline 28–42px, lead 20–26px. Body stays at 16px with 1.6 line height.

## Layout

- Single centered shell, max 1160px content width, gutters `clamp(20px, 5vw, 40px)`.
- Sections are separated by a full-bleed 1px border and `clamp(64px, 9vw, 120px)` vertical padding.
- Building uses a two-column card grid with 16:9 screenshots. Shipped uses an editorial list (thumbnail, name, one-liner, stack, domain) so the two groups never look the same.
- Experience and Stack use a split layout: sticky heading column on the left, rows on the right. Below 1024px the heading stacks on top.
- Breakpoints verified: 375, 768, 1280.

## Elevation & Depth

Hierarchy comes from borders and spacing, not shadow. The only shadow is a soft one on the hero graph panel. The hero graph sits on a dotted grid with a faint amber radial glow, the same treatment as `header.svg`.

## Shapes

Radius is small and consistent: 10px for controls, 14px for cards and screenshot frames, full pills for tags and graph nodes. Avatar is circular.

## Components

- **button-primary**: amber fill, near-black text, 44px tall. One per view (Email me).
- **button-secondary**: transparent with a strong border (Download CV).
- **screenshot-frame**: 16:9, 1px border, 14px radius, image `object-fit: cover`. On hover the border turns amber and the image scales by 2.5%.
- **card-raised**: open-source tool cards; raised background, 24px padding.
- **section-path**: mono amber label above every h2, written as a shell path.
- **meta-text**: mono, subtle, for dates, domains, stack lines.
- **tag**: pill outline in mono for "contributor", "open source", "mobile", years.

## Do's and Don'ts

- Do keep every piece of content visible on first paint. No scroll-triggered reveals, no `opacity: 0` initial states, no JS-gated content.
- Do respect `prefers-reduced-motion`: the graph flow, pulse and caret animations stop.
- Do use real product screenshots from the README assets (`assets/img/work/*.webp`, 640w and 1200w).
- Do keep copy to one line per project and source every fact from the README or the previous site.
- Don't add a framework, build step, external font or icon CDN. The site is static files served as-is.
- Don't introduce a second accent color, gradients on text, glassmorphism cards or animated counters.
- Don't use emoji in the UI.
