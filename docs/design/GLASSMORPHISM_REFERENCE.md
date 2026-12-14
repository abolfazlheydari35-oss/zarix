# ZARIX — Visual Reference & Glassmorphism Design Brief

**Status:** Approved visual direction from the user; implementation has not started.
**Date:** 2026-12-14
**Audience:** Claude and every future AI/human contributor working on ZARIX.

This document is a required companion to `PROJECT_CONTEXT.md`. Read both before touching UI code. The user's latest clarifications in this document supersede any older generic interpretation of "glass UI".

## 1. User-selected visual references

The user selected the visual styles numbered **2, 11, and 14** from the two previously shared reference batches. The intended source pages are:

1. **Reference 2 — Glassmorphism Banking app UI (Zhenya Kombarova, Dribbble):** https://dribbble.com/shots/15364870-Glassmorphism-Banking-app-UI
2. **Reference 11 — Gold Investment App (Diana Larussa, Dribbble):** https://dribbble.com/shots/24925610-Gold-Investment-App
3. **Reference 14 — Cardex Wallet / Liquid Glass (Shuva Design Agency, Behance):** https://www.behance.net/gallery/236026255/Cardex-Wallet-Mobile-App-Liquid-Glass-UXUI-Design

**Important:** These are visual inspiration references, not permission to copy their exact screens, branding, illustrations, source files, or proprietary assets. Open the source pages to inspect the images and full projects. Preserve creator attribution. Build an original ZARIX visual identity and original app screens.

**Asset availability note:** The user has now uploaded three visual reference images to `docs/design/`. These are user-provided inspiration images, not verified copies of the three linked creator projects. Their exact paths and intended interpretation are recorded in Section 10 below. The original source pages remain useful for inspecting the selected projects.

## 2. What the user means by "real premium glass"

The requirement is not satisfied by putting a translucent fill and a large blur behind ordinary Flutter cards. The overall material and craft must visibly read as premium, dimensional glass:

- Frosted/translucent glass with carefully controlled transparency and background visibility.
- Layered depth: foreground glass, subtle inner/outer edge definition, restrained reflections, believable highlights and soft occlusion.
- Refined iridescent/holographic color reflections that feel integrated into the glass material. They may softly shift across edges/surfaces, but must not look like cheap neon outlines, RGB strips, loud rainbow gradients, or excessive glow.
- Sophisticated light behavior: soft directional reflections, subtle specular highlights, delicate color separation, and restrained depth.
- Surfaces must remain readable and tactile; price figures and financial information always take priority over decoration.
- The result must feel intentional and art-directed, not like a generic template, default Flutter Material cards, or a stack of blur effects.
- Use glass selectively: hero price panel and a few important feature panels. Do not put every row, button, field, tab, or navigation item inside a glass card.
- Keep the overall composition spacious, calm, minimal, and premium. Avoid clutter, unnecessary labels, excessive shortcuts, repeated oversized cards, and dense grids.

## 3. Six approved palettes — multi-color, never monochrome

All six themes share exactly the same component geometry, layout, typography, spacing, glass material treatment, hierarchy, and motion language. **Theme switching changes the coordinated color palette only.** Do not redesign individual screens per theme.

1. **Dark Gold (default):** deep charcoal/near-black foundations; warm graphite secondary surfaces; champagne gold highlights; warm ivory text; restrained semantic green/red.
2. **Light Gold:** ivory/cream foundations; warm white surfaces; muted champagne/brushed gold highlights; dark warm-grey text; restrained semantic green/red.
3. **Midnight:** deep navy foundations mixed with charcoal/slate surfaces; muted champagne/soft-gold highlights; warm off-white text; restrained teal/green and red for market meaning. **Do not turn every element blue.**
4. **Emerald:** deep emerald foundations balanced with dark neutral/graphite surfaces; warm gold highlights; soft ivory text; distinct semantic green/red that remain readable against the theme.
5. **Platinum:** graphite/charcoal foundations; layered cool-grey surfaces; silver/platinum highlights with limited warm neutral accents; clear warm-white text; semantic green/red.
6. **Purple:** a rich, deep violet/plum foundation balanced with charcoal and dark neutral surfaces; translucent violet-tinted glass with subtle lavender/lilac reflections; restrained champagne or soft-silver highlights; warm off-white text; semantic green/red kept distinct and accessible. Purple must feel elegant and premium, not neon, candy-colored, or overwhelmingly saturated.

For every palette define distinct tokens for: background, secondary background, surface, elevated surface, glass tint, glass border, glass highlight, primary text, secondary text, muted text, primary accent, secondary accent, positive, negative, warning, chart series, navigation selected/unselected, and focus/pressed states. Ensure contrast and accessibility. Do not apply one hue indiscriminately to all surfaces or icons.

Holographic reflections may contain several subtle complementary hues, but their intensity and tint must be tuned to the active palette. They are a material effect, not a replacement for the palette system.

## 4. Screen-by-screen direction

Keep the six existing destinations and all current functionality:

- **Home:** compact brand/header; discreet source and last-update metadata; one dominant featured 18K gold panel; only a few important secondary quotes in a tidy compact layout; a small, clearly grouped shortcut area. Do not put every market instrument on Home.
- **Gold & Coins:** separate gold and coin sections; spacious hierarchy; compact rows for secondary instruments; each coin type has its own correct, distinct verified visual; gold has its own dedicated symbol/image.
- **Currencies:** clean consistent list; small correct flag in the same position; currency name/code, price, and subtle movement. Correct flags: USD United States, EUR European Union, TRY Turkey, IRR/IRT Iran.
- **Calculator:** one task at a time; clear mode selection; calm input hierarchy; prominent result; detailed breakdown secondary/collapsible. Preserve existing calculation behavior and financial precision.
- **Charts:** readable chart with sufficient space; clear instrument and range selection; legible values; show only real supported historical data.
- **Settings:** grouped sections for appearance, display/number format, refresh/data, and about/help. Theme selection previews the six approved palettes.

Navigation must remain clear, readable, RTL-correct, and easy to tap. Keep the existing six destinations: Home, Gold & Coins, Currencies, Calculator, Charts, Settings.

## 5. Visual assets and provenance

- Currency flags must be correct and visually consistent.
- Emami, Bahar Azadi, half, quarter, and gram coins must not share one generic coin image. Each asset must be matched to the actual coin type and verified against a reliable reference.
- Gold gram/mesghal/XAU use a separate gold-specific symbol/visual, not a coin image.
- Keep crop, lighting, scale, and image quality consistent across the asset family.
- Prefer optimized local assets with documented source/licence/provenance and graceful loading fallbacks. Do not rely on remote image requests for core UI decoration.
- Never fabricate a realistic-looking coin design and present it as an authentic Iranian coin.

## 6. Motion and performance are part of the design

The user reports that the installed app feels slow; the cause is unknown. Do not assume blur or animation is the cause without measurement.

- Profile on an actual Android device in profile/release mode.
- Measure startup, screen transitions, scroll smoothness, tap response, image loading/memory, frame rendering, and behavior during market refresh.
- Inspect BackdropFilter/blur, shadows, opacity, clipping, animations, nested scrollables, image dimensions, and unnecessary widget rebuilds.
- Avoid blur on long lists and repeated rows. Prefer carefully composed translucent surfaces where full blur is unnecessary.
- Use lazy lists/grids, scoped state updates, stable keys, appropriately sized cached assets, debounced inputs, and avoid repeated network work.
- Motion should be subtle, polished, lightweight, and purposeful. It must not delay taps, hide prices, or cause dropped frames. Respect reduced-motion preferences where practical.
- Record actual measurements before and after changes. Source inspection alone is not proof of a performance improvement.

## 7. Mandatory implementation and review sequence

1. Read `PROJECT_CONTEXT.md`, `AGENTS.md`, this file, and the latest change/error log.
2. Inspect the current app and identify why the installed Home screen was rejected. Do not start from a blank project.
3. Build a coherent design-token/material system for the six multi-color palettes.
4. Redesign Home first, then all remaining five screens using the same design system.
5. Add and verify correct flags, individual coin visuals, and the gold symbol, with provenance.
6. Profile and optimize real-device performance; record measurements.
7. Build and install the actual Android app. Capture actual screenshots of all six screens in Dark Gold and at least one alternate theme.
8. Visually inspect spacing, glass material quality, holographic restraint, contrast, RTL, image loading, scrolling, and touch targets. Compile success is not visual approval.
9. Keep the active bug list and chronological log accurate. Do not mark the UI accepted or performance fixed until verified.
10. Obtain the user's visual approval before calling the redesign complete or treating it as the final release.

## 8. Explicit anti-goals

- No cheap-looking glass: simple blur behind generic cards is insufficient.
- No excessive neon, hard glowing outlines, strong rainbow gradients, or distracting holographic effects.
- No monochrome themes (especially an all-blue Midnight theme).
- No crowded Home screen or oversized repeated cards.
- No generic identical coin art for every coin.
- No fake prices, chart history, coin authenticity, or source metadata.
- No removal of existing functionality, market-data logic, calculations, history, or navigation just to simplify the UI.
- No claims of completed implementation, successful device tests, or measured speed improvements unless actually performed.

## 9. Current status

This is a documentation/handoff update only. No Flutter/Dart source code, app assets, animations, themes, or runtime behavior were changed by adding this document. No Flutter tests, APK build, install, screenshots, or device profiling were run as part of this documentation update.


## 10. User-uploaded visual reference images — added 2026-12-14

The following three PNG files are present in the repository and were opened and visually inspected. Claude and future contributors **must inspect all three images directly** before implementing the glass material and theme styling:

1. `docs/design/Screenshot 2026-12-14 093938.png` — purple glass/weather UI. Useful for translucent layered panels, soft purple-tinted reflections, depth, and how the background interacts with glass. Treat the weather content and purple palette as visual examples only; ZARIX must use its approved five palettes.
2. `docs/design/Screenshot 2026-12-14 094112.png` — green glass/analytics UI. Useful for restrained green-tinted glass, transparent lower panels, clean data hierarchy, and the relationship between chart/data content and glass surfaces. Do not copy its energy-dashboard layout or green-only palette.
3. `docs/design/image.png` — dark banking/wallet UI. Useful for compact financial information, dark layered surfaces, restrained gradients/reflections, and card/list hierarchy. Do not copy its branding, content, or exact screen composition.

**How to combine these references:** Use the uploaded images as additional concrete visual guidance alongside the three selected source projects in Section 1. Extract material quality, depth, reflections, translucency, and visual restraint—not their unrelated product layouts or color schemes. The ZARIX design must still follow the approved six coordinated palettes and six-screen structure in this document.

**Repository check:** All three files were confirmed present on the `main` branch and their PNG contents were successfully retrieved and visually inspected. No app source code or runtime assets were changed by this reference upload.


## 11. New approved theme — Purple (added 2026-12-14)

The user has explicitly approved adding the purple color direction visible in the uploaded purple glass reference as a **sixth selectable theme**, named **Purple**. It is an addition to—not a replacement for—the existing five themes.

- Palette: deep violet/plum + charcoal/graphite + muted lavender/lilac glass reflections + restrained champagne or soft-silver highlights + warm off-white text.
- Preserve clear semantic green/red for market movement; do not recolor positive/negative market meaning purple.
- Use purple in the coordinated surfaces, glass tint, border/highlight, selected navigation, focus/pressed states, and chart series as appropriate. Do not make every surface or every icon the same purple.
- Glass material, layout, component geometry, typography, spacing, shapes, image treatment, and motion remain identical across all six themes. Only the coordinated color tokens change.
- Keep the uploaded purple reference image at `docs/design/Screenshot 2026-12-14 093938.png` as inspiration for glass depth/reflection and violet tint—not as a literal screen or exact color-copy target.
- Add a Purple preview and selectable option to Settings. Verify text contrast, price readability, chart distinction, and positive/negative states.
