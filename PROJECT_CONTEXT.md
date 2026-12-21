# ZARIX — Project Context, Product Specification, and Handoff Notes

> **Purpose of this file:** This is the durable source of project context for every human or AI developer who opens this repository. Read it before planning or changing code. Keep it current after every meaningful inspection, edit, test, failure, or build attempt.

## 1. Product identity and final goal

- **Product:** ZARIX (زریکس), a Persian-language Android financial-market companion.
- **Primary purpose:** Present verified gold, coin, and foreign-currency prices relevant to the Iranian market; help users understand and compare values through financial calculators and historical charts.
- **Final delivery goal:** A polished, reliable, installable Android APK. Source-code changes alone are not completion.
- **Main language:** Persian (Farsi), with full right-to-left layout. Brand name and logo use English lettering.
- **Audience/context:** People who want a clear view of Iranian gold, coin, and currency prices and practical conversions/calculations. The app is informational; it must not present itself as investment advice.
- **Current repository implementation:** Flutter/Dart. Preserve and improve the existing architecture. Do not migrate frameworks merely for convenience. A migration requires a clear technical reason and an explanation before major changes.

## 2. Product requirements (from the original project brief)

### Identity, language, and visual direction
- One consistent Premium Fintech visual identity across all themes. Dark Gold is the default palette: deep charcoal/black surfaces, champagne-gold accents, warm-white text, and restrained green/red market movement colors. The other four palettes recolor this same design system; they do not create different styles.
- Clean cards, deliberate spacing, readable hierarchy, usable touch targets, responsive Android layouts, purposeful animation.
- **Glassmorphism direction (user-confirmed refinement):** The key/primary UI areas should have a frosted-glass appearance. This specific user decision refines the original brief's generic warning against unnecessary glass effects: use glass deliberately on primary price cards and prominent panels, not indiscriminately on every control. Use restrained translucent surfaces, subtle blur, fine low-contrast borders, and palette-aware highlights. Maintain strong text contrast, clear hierarchy, and legible charts/data. Avoid excessive gradients, bright glowing outlines, heavy blur, clutter, and generic template styling.
- Full RTL; Persian numerals and Jalali dates where appropriate; retain international market symbols such as USD, EUR, TRY, XAU, and 18K.
- Vazirmatn is the preferred Persian typeface.

### Themes, visual identity, and motion — current approved requirements

- Use exactly **six selectable color palettes**: **Dark Gold** (default; charcoal and champagne gold), **Light Gold** (ivory/cream, white and gold), **Midnight** (deep navy and soft gold), **Emerald** (deep emerald and warm gold), **Platinum** (graphite and silver/platinum), and **Purple** (deep violet/plum, charcoal, subtle lavender glass reflections, restrained champagne/silver highlights, and warm off-white text). Purple is an approved sixth theme, not a replacement.
- All six palettes share one identical design system. Theme selection changes colors only; it must not change page layouts, component designs, typography, spacing, shapes, image treatment, or animation behavior.
- **The approved visual direction is Luxury Minimalism + restrained Glassmorphism.** The current installed UI screenshot was explicitly rejected by the user: it feels cluttered, visually generic, poorly arranged, and not like the agreed premium glass design. Do not treat the current screenshot as an accepted design reference.
- The app must feel calm, elegant, premium, spacious, and immediately understandable. Prioritize a clear visual hierarchy, generous negative space, aligned elements, consistent spacing, restrained typography, and a small number of meaningful focal points. Never cram unrelated cards, shortcuts, labels, icons, and prices together.
- Each screen must have one clear primary focus. Secondary information should be quieter and smaller. Group related actions together, use consistent alignment and card dimensions, and avoid duplicated information or decorative controls that do not help the user.
- Glass treatment must be visibly convincing but restrained: translucent layered surfaces, subtle background blur, fine low-contrast borders, carefully controlled reflections, and soft palette-aware light. Use glass primarily on the main price panel and a few important panels. Do not turn every row, button, field, or card into a blurred glass surface. Avoid thick outlines, harsh glow, excessive gradients, heavy shadows, and noisy textures.
- **Home screen composition:** a quiet brand/header area; discreet last-update/source status; one dominant featured price panel (default focus: 18K gold); a compact, consistently aligned secondary area for the most important currency/coin quotes; and a small, clearly grouped set of shortcuts. Do not show every instrument as a large repeated card on Home. Detailed instrument lists belong on their dedicated screens. Keep the home screen short, balanced, and scannable.
- **Currency visuals:** every displayed currency must have its correct national/supranational flag, rendered as a small, elegant, consistently positioned visual marker on the currency item/card. Use clean, high-quality assets with consistent dimensions and no oversized flags. USD uses the United States flag, EUR the European Union flag, TRY the Turkish flag, and IRR/IRT the Iranian flag. Do not substitute generic emoji if they render inconsistently across Android devices.
- **Coin visuals:** each supported coin type must have its own accurate, attractive gold-coin image based on a verified reference. The image should make the instrument instantly recognizable, with consistent framing, lighting, scale, and visual quality across the set. Do not reuse one generic coin image for all coin types, and do not invent a design that could be mistaken for an authentic coin. Keep the coin name and verified price clearly readable beside/below the image. Confirm asset source/licensing before inclusion.
- **Gold visuals:** gold instruments must use a distinct, elegant gold-related symbol or image (for example a refined gold ingot / gold emblem), not a currency flag or an unrelated generic icon. Keep this visual family consistent with the coin and currency assets.
- All flags, coin images, and gold symbols must be visually coherent: similar level of realism, lighting, crop, scale, and finish. They should enhance recognition, not add clutter. Use optimized local assets where possible; avoid loading large remote images during scrolling.
- Navigation must be easy to scan, consistently spaced, and visually quiet. Keep the existing product sections and their functionality; do not remove or hide core destinations merely to make the screen look simpler. Use clear labels and a coherent icon family, with no crowded or ambiguous arrangement.
- Typography must use the bundled Vazirmatn family where appropriate, with carefully differentiated title, price, metadata, and helper-text sizes. Prices must remain the most legible data on market cards. Maintain Persian RTL layout, Persian numerals/Jalali dates where appropriate, and international symbols such as USD, EUR, TRY, XAU, and 18K.
- Keep market movement colors subtle and accessible. Do not let green/red badges dominate the page. Display source, quote time, and freshness clearly but unobtrusively.
- Use professional, smooth, purposeful, lightweight animations only where they improve feedback or orientation. Avoid continuous decorative motion, bouncing, excessive transitions, and animations that delay interaction or obscure prices. Respect reduced-motion preferences where practical.
- Coin/currency/gold imagery and UI decoration must not imply unsupported financial claims or fabricate price data.

### Next-version scope — reset

The previous version's implementation/edit brief has been retired because those requested changes have been carried out. No new next-version edits are currently specified. Add only the user's new, explicit requests here when provided; do not reapply the retired brief. The current app behavior, architecture, verified implementation status, and unresolved items remain documented in their respective sections below.

### Main application sections
1. Home
2. Gold and Coins
3. Currencies
4. Smart Calculator
5. Charts
6. Settings

All sections should be connected and functional.

### Home
Show available and verified values for 18K gold, 24K gold, gold mesghal, supported coins, USD, EUR, and TRY. Where trustworthy data exists, show market movement, last-update time, source, and freshness. Provide shortcuts to useful currency and gold calculations.

### Gold and coins
Target instruments:
- 18K gold per gram
- 24K gold per gram
- Gold mesghal
- Emami coin
- Bahar Azadi coin
- Half coin
- Quarter coin
- Gram coin
- International gold ounce (XAU)

Only show an instrument when its price is supported by validated data. Never invent or fill missing prices.

### Currencies
Initial target currencies:
- USD — US Dollar
- EUR — Euro
- TRY — Turkish Lira
- IRR — Iranian Rial
- IRT — Iranian Toman

Support conversions among supported currencies, including examples such as TRY→USD, EUR→Toman, USD→Rial, and Toman→EUR. Keep the invariant **1 Toman = 10 Rial** correct. Users should be able to switch displayed price units between Toman and Rial.

### Smart financial calculator
The intended calculator is an integrated financial calculator, not a generic four-function calculator. Required modes:
A. Currency conversion between supported currencies.
B. “How much gold can I buy?” — input money in Toman, Rial, USD, EUR, or TRY; estimate grams of 18K or 24K gold.
C. “What is my gold worth?” — input weight and purity; estimate value in Toman, Rial, USD, and EUR.
D. Current gold value — price per gram, mesghal, coins, and XAU, with USD conversions when supported.
E. Purchasing-power comparison — compare an amount (for example 200 million Toman) with supported currencies and gold weight.
F. Jewelry price estimator — weight, purity, making fee, seller profit, adjustable tax; show raw gold, making fee, profit, estimated tax, and final estimate separately.

Calculations should update as inputs change, use reliable decimal arithmetic and appropriate financial rounding, and never calculate from formatted display strings. Jewelry tax must be configurable and clearly described as an estimate; do not hardcode legal tax rules without checking current official requirements.

### Market data and API requirements

**Current provider plan:** NerkhAra is the intended primary source; Iran Market (TGJU) remains the secondary fallback. This is the approved provider order in the current app wiring, but NerkhAra's Dart provider is still a stub and is not yet delivering prices. Do not describe the app as integrated with NerkhAra until the provider parser and tests are implemented.

- Primary: NerkhAra — https://nerkhara.com/en/api/
- Bulk latest endpoint: https://nerkhara.com/api/v1/latest.json
- API index/schema catalogue: https://nerkhara.com/api/v1/index.json
- Secondary: Iran Market — https://iran-market.github.io/
- Current Iran Market quote endpoint: `data/latest-toman.json`; historical data is read from the provider's `data/history/` paths.

#### NerkhAra API — verified contract and implementation notes (checked 2026-12-14)

**Verification status**
- The official API documentation and live `index.json` were inspected. The index identifies the version as `nerkhara/v1`, lists the endpoint templates, units, methods, and supported IDs.
- GitHub Actions run **#27**, run ID `49197244215`, successfully fetched `https://nerkhara.com/api/v1/latest.json` and the API documentation with `curl`. The first 4,000 bytes of the actual response were printed in the job log and an `api-samples` artifact (ID `16711380249`) was uploaded. This proves that the bulk endpoint was reachable from that runner at that time; it does not prove continuous uptime or that ZARIX's Dart mapper works.
- The response sample showed a root object with `api`, `generated_utc`, `attribution`, `documentation`, root `stale`, and an `items` array. The USD item included the fields listed below. The API index independently confirms the ZARIX target IDs listed in the mapping table.
- Important distinction: the same workflow's Dart live check printed `NerkhAra: notConfigured (0)` because `NerkhAraProvider.fetch()` still throws `ProviderNotConfigured`. The live-check step is marked `continue-on-error`; its green step conclusion must not be interpreted as a successful NerkhAra integration.

**Endpoints**
- `GET https://nerkhara.com/api/v1/latest.json` — bulk latest response; documented JavaScript example reads the `items` array and finds an item by `id`. This is the preferred ZARIX polling endpoint: one request can supply all required instruments.
- `GET https://nerkhara.com/api/v1/latest/{id}.json` — one instrument; response wraps the rate in `item`.
- `GET https://nerkhara.com/api/v1/index.json` — catalogue of IDs, families, names, units, history availability, endpoint templates, and terms. Use for development/schema discovery, not on every price refresh.
- `GET https://nerkhara.com/api/v1/history/{id}.json` or `.csv` — historical daily series for supported IDs.
- `GET https://nerkhara.com/api/v1/openapi.json` — OpenAPI 3.1 description.
- `GET https://nerkhara.com/data/days-{jalali_year}.json` — daily rates by Jalali year.

**Response shape and fields**
- Bulk response: root metadata plus `items: []`; each element is a rate object.
- Single-rate response: root metadata plus `item: {}`.
- Rate fields documented and observed in the sample: `id`, `family`, `name.en`, `name.fa`, `unit`, `price`, `price_irt`, `change_pct`, `low_24h`, `high_24h`, `spread_pct`, `sources`, `method`, `as_of`, `updated_utc`, `stale`, `page.fa`, `page.en`, and `history.json/csv/first/last`. Some values are legitimately null or unavailable; never assume every optional field is populated.
- `generated_utc` is when the response file was generated. It is **not** the individual quote timestamp.
- `updated_utc` is when that rate was read/updated and is the timestamp to retain for the quote. `as_of` is the market date described by a once-daily published value; retain it if the data model is extended to expose it.
- `price` is denominated by `unit`: `IRT` = toman (1 toman = 10 rial), `USD` = US dollars, and `USDT` = Tether. Do not treat USDT as USD. For ZARIX's current target instruments, all local rates are `IRT`, while XAU is `USD`.
- `change_pct` is the percentage change over 24 hours where available. `sources` and `spread_pct` describe source count and spread. `method` may be `average`, `lead`, `derived`, `volume-weighted`, or `published`. A `derived` value is calculated from the dollar and an international rate; a `published` value may be published once daily.
- Root and per-item `stale` fields exist. Check the per-item flag as well as timestamp age and plausibility; never trust the flag alone. A missing rate may be omitted, and optional fields may be null.

**ZARIX instrument-to-ID mapping confirmed in the NerkhAra index**
| ZARIX instrument | NerkhAra ID | Unit in index | History listed |
|---|---|---|---|
| USD | `usd` | IRT | yes |
| EUR | `eur` | IRT | yes |
| TRY | `try` | IRT | yes |
| 18K gold / gram | `gold-18k` | IRT | yes |
| 24K gold / gram | `gold-24k` | IRT | yes |
| Gold mesghal | `gold-mesghal` | IRT | yes |
| Emami coin | `coin-emami` | IRT | yes |
| Bahar Azadi coin | `coin-bahar-azadi` | IRT | yes |
| Half coin | `coin-half` | IRT | yes |
| Quarter coin | `coin-quarter` | IRT | yes |
| Gram coin | `coin-gram` | IRT | yes |
| International gold ounce | `xau` | USD | yes |

The index confirms that these IDs are defined and that history is listed for them. It does **not** guarantee that every item has a usable price in every latest response: the parser must handle an omitted item, null optional values, or a stale quote without inventing a value. Do not expand ZARIX's displayed instruments merely because NerkhAra offers many other IDs.

**Access, cadence, limits, and attribution**
- The provider documents the API as free, including commercial use, with no API key or sign-up required.
- The data is rebuilt every 10 minutes. ZARIX should normally make one bulk request per scheduled refresh, not one request per instrument. The provider documents 10 requests/second per address with a burst of 60; requests beyond the limit receive HTTP 429. Polling more frequently than once a minute is not useful.
- The provider's terms require naming NerkhAra and linking to `https://nerkhara.com` where the figures are shown, and retaining the time each figure was read. A link hidden only in Settings does not satisfy the published wording. Keep the attribution subtle, but visible on screens displaying its figures, and preserve the quote timestamp.
- NerkhAra describes its values as Tehran free-market readings, not the Central Bank's official rates or trade quotes, and provides no warranty. Its terms also state that it grants no rights in underlying source data; review source-data rights before any redistribution beyond displaying the API results.

**Required Dart implementation behavior**
1. Fetch the bulk `latest.json` once per refresh using the existing HTTPS fetcher; parse `items` by exact `id`. Do not issue 12 separate requests for the 12 current instruments.
2. Map only the 12 IDs in the table above. Require a numeric positive `price`, a supported `unit`, and a parseable `updated_utc`; reject missing, malformed, future-dated, implausible, or stale data according to shared validation rules.
3. Normalize `IRT` directly to ZARIX's internal toman convention. Keep `USD` values as USD for XAU. Reject unexpected units; never silently convert `USDT` to `USD` or infer a unit from an ID.
4. Set `sourceId: 'nerkhara'`, `fetchedAt` to the actual fetch time in UTC, `marketTime` from `updated_utc`, `changePct` from `change_pct` when numeric, and `providerStale` from the per-item `stale` flag. Keep the full quote from one provider; do not merge fields from Iran Market.
5. Handle absent items and null optional fields independently. A null `change_pct` is not a reason to discard an otherwise valid price. Preserve `sources`, `spread_pct`, `method`, and `as_of` in an extended quote metadata model only if the UI/review workflow needs them; do not overload `price` or `marketTime`.
6. Add fixtures copied from an actual response (with retrieval time and endpoint documented) and tests for each mapping, IRT/USD handling, USDT rejection, null optional fields, missing IDs, malformed JSON, invalid/future timestamps, stale flags, and partial responses.
7. Keep the existing repository selection policy: NerkhAra is primary; Iran Market fills missing/failed/stale primary quotes. A selected quote must retain its own source ID and timestamp. If both providers have a quote and prices differ beyond the existing review threshold, flag it for review; never average the providers together.
8. Keep history integration separate from current quotes. NerkhAra's daily history may be evaluated later, but do not replace the current Iran Market history path until the history schema and units are independently inspected and tested.

General market-data rules:
- Never use random, fabricated, or guessed prices.
- Validate timestamp and value plausibility; do not trust a `stale=false` flag by itself.
- Cache valid data and use controlled refresh intervals.
- Use fallback data only when it passes validation.
- Never silently combine prices from different providers. Preserve per-quote source and timestamp.
- Detect absent, stale, malformed, or abnormal data. Show unavailable when a price cannot be verified.
- Never embed secret API keys in the Android app. Do not add a paid provider or mandatory private server without explaining the need first.

### Charts and settings
- Charts should use real available history for gold, USD, EUR, TRY, and coins where history exists. Offer selectable time ranges only where the underlying data supports them. Never fabricate or interpolate history.
- Settings should cover Toman/Rial display, theme, number formatting, refresh preference, app information, source attribution, and basic troubleshooting.

### Reliability, tests, and delivery
- Separate UI, calculations/business logic, and market-data services.
- Handle network failures, malformed responses, missing/stale prices, and invalid input without crashing.
- Keep secrets out of source control; avoid unnecessary dependencies.
- Add meaningful tests for financial arithmetic, conversions, provider mapping, stale/missing data, and history.
- Test navigation and main screens, calculations, provider integration, and offline/stale/error states.
- Resolve build errors, build a release APK, verify the build actually succeeded and the artifact exists, and provide its exact location and installation instructions.
- Never say an APK is ready unless a successful build and artifact have been verified.

## 3. Current technical architecture (verified from repository files)

- **Framework:** Flutter / Dart (root `pubspec.yaml`; Android app setup script and GitHub Actions workflow).
- **App package:** `zarix`; current declared version `1.0.0+1`.
- **Core package:** `packages/zarix_core`, a separate Dart package for market models, providers, validation, caching/repository behavior, calculations, formatting, and history.
- **UI:** `lib/`; app bootstrap/state/theme and screen widgets.
- **Preferences:** `shared_preferences`.
- **Font:** bundled Vazirmatn assets.
- **Tests:** dependency-free core runner at `packages/zarix_core/test/run.dart`; Flutter test command is also present in CI.
- **Android setup:** `tool/setup_android.sh`.
- **CI/build:** `.github/workflows/build-apk.yml` builds debug and release APKs and uploads the APK artifact. It also attempts optional live checks/API sample capture.

### Main source areas
- `lib/main.dart`, `lib/app/app.dart`, `lib/app/state.dart`: app startup, application state, and shared wiring.
- `lib/ui/shell.dart`: main navigation shell.
- `lib/ui/screens/home.dart`: home dashboard.
- `lib/ui/screens/markets.dart`: gold/coin and currency market lists.
- `lib/ui/screens/calculator.dart`: calculator interface.
- `lib/ui/screens/charts.dart`: history/chart interface.
- `lib/ui/screens/settings.dart`: preferences, source status, privacy, and app information.
- `packages/zarix_core/lib/src/models.dart`: financial instruments, quote/snapshot and related models.
- `packages/zarix_core/lib/src/providers.dart`: provider interfaces, HTTPS fetch, shared price validation, Iran Market mapping, and the currently unimplemented NerkhAra provider stub.
- `packages/zarix_core/lib/src/repository.dart`: source selection/fallback/cache orchestration.
- `packages/zarix_core/lib/src/calculator.dart`: financial calculation engine.
- `packages/zarix_core/lib/src/decimal.dart`: fixed-point decimal arithmetic.
- `packages/zarix_core/lib/src/format.dart`: Persian formatting/date helpers.
- `packages/zarix_core/lib/src/history.dart`: historical price parsing and chart range resampling.

## 4. Implementation status and known gaps (based on code inspection, not a successful runtime test)

### Implemented in source
- Flutter application and six-section navigation/screen structure exist.
- Persian RTL-oriented UI and bundled Vazirmatn font exist.
- Dark theme and Toman/Rial display preferences exist; automatic refresh preference is exposed in settings.
- Market instruments and financial models exist.
- A fixed-point `Dec` implementation uses `BigInt` and supports Persian/Arabic digits and common separators.
- Iran Market provider fetches `latest-toman.json`; mapper reads categorized symbols, checks currencies/units, converts IRR to IRT where needed, validates positive prices/timestamps, and carries source/freshness/review metadata.
- A market repository, fallback/cache abstractions, and a refresh service exist.
- Calculator engine and test cases cover currency conversion, Toman/Rial, gold weight/value, mesghal, XAU ounce handling, jewelry breakdown, invalid/missing input, and freshness.
- History repository reads daily close series from Iran Market history files. Chart UI offers daily, weekly, and monthly views; weekly/monthly are resampled from real daily closes (last close per period), not independent intraday or higher-frequency feeds.
- Settings disclose that Iran Market/TGJU data is approximately 30-minute publication data, not live tick data.
- GitHub Actions workflow is configured to run core tests, optional live checks, Flutter analysis/tests, and debug/release APK builds.

### Explicitly incomplete or requiring verification
1. **NerkhAra API is reachable and its schema/IDs are now documented, but the app provider is not implemented.** Official documentation and the live index were inspected; GitHub Actions runs #27 and #28 successfully fetched the bulk JSON and docs and uploaded sample artifacts. However, `NerkhAraProvider.fetch()` still throws `ProviderNotConfigured`, and the same run's live-check output explicitly reported `NerkhAra: notConfigured (0)`. The actual response has not yet been parsed by a Dart provider or covered by provider-mapping tests. The old code comment's prerequisite (inspect a real response) has now been met; implementation and tests are the next task. The latest run #28 (ID `49205954727`) reconfirmed `NerkhAra: notConfigured (0)` and `Iran Market (TGJU): ok (12)`.
2. **Live market reliability is not yet proven.** Run #28's live-check output (same result as #27) showed Iran Market (TGJU) returning 12 quotes, including TRY and all 12 current ZARIX instruments, but most local quote timestamps were already delayed at that run; XAU was current. This is a dated observation, not a guarantee of current availability. NerkhAra's HTTP endpoint was reachable, but its items have not yet been mapped/validated by app code.
3. **History is daily-close data and cache refresh is incomplete.** The current repository reads Iran Market daily closes only; it has no intraday history. `HistoryRepository` memoizes each instrument indefinitely and chart pull-to-refresh only refreshes current quotes, not history. Do not imply charts are live or intraday. Availability varies by instrument.
4. **Visual/runtime verification remains necessary.** The approved specification calls for five palettes and frosted-glass primary cards/panels, but the current theme code exposes only a dark/light toggle and `Panel` uses opaque card surfaces without blur. Reading UI code does not establish device appearance or responsive behavior.
5. **Build/test state is unknown until CI or local commands are run.** The existence of a workflow is not evidence that a build passed. Check the latest workflow run and artifacts before reporting success.
6. **Security and repository visibility need a deliberate check.** Do not assume the repository is private merely because the original brief requests privacy. Check visibility and scan for accidentally committed secrets before any release or change in access.
7. **Feature-by-feature acceptance is not complete.** Compare all six calculator modes and all requested screens against the brief; distinguish a present UI from a complete, correctly tested feature.

## 5. Working rules for every AI or human developer

1. Read this file and the root `AGENTS.md` before changing anything.
2. Inspect the current code and Git history relevant to the task. Do not assume this document is newer than the code; if they disagree, verify the current source and update this document.
3. Preserve existing useful work. Do not rewrite or migrate the project without a concrete reason.
4. Do not invent market data, API fields, symbols, units, timestamps, legal tax rules, test results, or build outcomes.
5. For provider changes, capture/inspect a real response (or clearly label a fixture), validate its schema/units/timestamps, add tests, and document provider/fallback behavior.
6. Keep financial calculations in `zarix_core`; keep presentation concerns in `lib`. Avoid duplicating business logic in widgets.
7. Add or update tests for every meaningful change to calculations, providers, parsing, caching, and history.
8. Run the narrow relevant tests first, then the full core tests, `flutter analyze`, `flutter test`, and APK build as applicable. Record exact commands and actual outcomes.
9. Never claim a test, live API check, device test, or APK build passed unless it was actually run and verified. Mark unrun checks as **not run**.
10. Do not commit credentials, private keys, tokens, or user secrets. Do not make the repository public or change access without explicit authorization.
11. Keep dependencies minimal. Explain any paid service, backend, permission, or migration before introducing it.
12. Avoid destructive operations. Before deleting/renaming files or replacing substantial code, inspect references and explain the reason.
13. Use small, focused commits with clear messages. Do not amend or rewrite existing history unless explicitly requested.
14. **Maintain the change/error log below.** Every AI session that edits or attempts to edit the repository must append an entry stating what it inspected, files changed, behavior changed, commands/tests/builds actually run, exact errors/failures, unresolved issues, and the next recommended task. If no code was changed, say so. Never erase earlier entries; append new dated entries.
15. If a new AI cannot continue safely because context is missing, it must inspect the repository and this log first, then ask only for genuinely unavailable user decisions.

## 6. Next-version edit queue

> **Status 2026-12-21 (Claude, session 01AyXgZMj62HwmtQHfvBpeBY):** EDIT-001 to EDIT-007 were implemented in version 1.2.0 and pass CI (analyze, widget tests, release build, signature check, emulator smoke test). They are **implemented but not visually verified on a device**, so they stay here until the user has looked at the installed APK. EDIT-006: the code had no Alerts or Tips section (nothing to remove); the calculator's stale-price notice is a real data warning and was kept. EDIT-004: a request for the highest refresh rate was added, but no FPS was measured. The theme count is six, not five (the text below still says five in EDIT-002; six is correct).

The following requests are the active implementation brief for the next version. Implement them in the existing Flutter application; do not replace Flutter or redesign unrelated features. Inspect the current widgets, navigation, carousel/state management, and theme system before editing. Preserve existing business logic, price calculations, API behavior, and app data unless a requirement below explicitly changes the UI.

### EDIT-001 — Home layout, centered and larger cards, and carousel behavior

**Purpose:** Make the Home screen feel like the primary, visually dominant destination, with a balanced centered layout and a smooth, continuous card carousel.

**Requirements:**
- On the Home screen, align the cards centrally and symmetrically. Remove the current visual impression that cards are shifted, leaning, or biased toward one side. Keep card edges, spacing, and perspective visually balanced.
- Increase the size of the Home cards so their content is easier to see and the cards feel more substantial. Use the available screen space intelligently; avoid clipping, crowding, or making the layout unusable on smaller devices.
- Make the Home destination/section visually prominent and centrally emphasized compared with the other navigation destinations. It should be clearly the primary item and appear larger/more prominent than the others, while keeping navigation usable and consistent.
- When a user swipes between carousel cards/slides, animate the incoming card's opacity from 0% to 100% as it enters and becomes the active/center card. The outgoing/inactive card should transition smoothly rather than appearing abruptly. Coordinate opacity with the existing slide/scale/position animation so the transition feels fluid and intentional; avoid flicker, flashing, or unnecessary delays.
- Make the carousel circular/infinite: after the last card, the next swipe continues to the first card; swiping backward from the first card goes to the last. The transition must feel continuous, as if rotating around a 360-degree loop, without a visible hard stop or awkward jump. Do not duplicate visible cards or break their order/state.
- Keep gestures responsive and prevent animation work from causing dropped frames.

**Acceptance criteria:**
- Home cards appear centered, straight, balanced, and noticeably larger than before.
- The Home destination is the most prominent/centrally emphasized navigation item.
- On every swipe, the entering card fades smoothly from fully transparent (opacity 0) to fully visible (opacity 1).
- Forward and backward swipes wrap seamlessly at both ends of the carousel.
- Verify on narrow and wide screen sizes and test repeated fast swipes in both directions.

### EDIT-002 — Upgrade basic-looking controls and UI

**Purpose:** Replace the current basic/generic-looking options and UI elements with a more polished, modern, premium, and visually sophisticated interface.

**Requirements:**
- Review the app's visible options, controls, selectors, buttons, navigation elements, and related UI components that currently look basic or default.
- Redesign them to feel intentionally crafted and consistent with ZARIX's existing visual identity and approved theme system. Improve hierarchy, spacing, shapes, typography, icon treatment, feedback states, and subtle visual depth where appropriate.
- Use refined interaction states and tasteful transitions; avoid excessive decoration, clutter, or effects that reduce readability or performance.
- Apply the improvements consistently across the relevant app screens and all five existing themes. Do not introduce a new theme or change the established theme palettes as part of this edit.
- Do not replace functional controls with decorative elements: all existing actions and accessibility/usability must continue to work.

**Acceptance criteria:** The affected controls no longer look like uncustomized/basic default widgets; they look cohesive, premium, and deliberate in every theme, while all interactions remain functional.

### EDIT-003 — Remove the unwanted circular element under Home gold cards

**Purpose:** Remove the visual element that appears as a circle beneath/under the gold cards on the Home screen and currently looks like a bug.

**Requirements:**
- Locate and completely remove that unwanted circular decoration/indicator beneath the Home gold cards.
- Check whether it is generated by a decorative widget, page indicator, animation, or layout artifact; remove the actual source rather than merely hiding it with an overlay.
- Do not remove any meaningful gold-card content or a control that is required elsewhere.

**Acceptance criteria:** The unwanted circle is no longer visible under the Home gold cards in any theme or supported screen size.

### EDIT-004 — Improve rendering smoothness and target 120 FPS where supported

**Purpose:** Address the perceived sluggishness and make scrolling, swiping, and transitions feel as smooth as the device allows.

**Requirements:**
- Profile the current Flutter UI and identify avoidable frame drops, expensive rebuilds, oversized effects, unnecessary animation work, and other causes of sluggishness before applying optimizations.
- Set animation/rendering behavior to target up to 120 FPS on devices and displays that support a 120 Hz refresh rate. Respect the device's actual supported refresh rates and platform constraints; do not force an unsupported rate or claim that every device will run at 120 FPS.
- Where the platform/device supports it, request or allow the appropriate high-refresh-rate mode using a supported Android/Flutter approach. Ensure the app remains correct on 60 Hz and other refresh-rate devices.
- Optimize carousel transitions, opacity/transform effects, scrolling, and frequently rebuilt Home widgets. Avoid expensive blur/shader effects or repeated work on every frame where they are not necessary.
- Do not sacrifice visual quality or break animations simply to improve benchmark numbers.

**Acceptance criteria:**
- On a compatible 120 Hz device, the app can render animations at up to 120 FPS when system conditions permit.
- On 60 Hz devices, behavior remains smooth and stable at the supported refresh rate.
- Verify using Flutter performance tooling/profile mode and, if available, a real device; report measured results and any device/platform limitations. Do not report 120 FPS as verified without measurement.

### EDIT-005 — Show price-source attribution only once, discreetly in Settings

**Purpose:** Remove repeated price-source names/attribution from the normal app UI while retaining a single discreet disclosure in Settings.

**Requirements:**
- Remove price-source/provider names, labels, links, attribution text, and source badges from all normal app screens, cards, charts, and other user-facing price displays.
- Keep the source/provider information in exactly one place: a small, unobtrusive text entry in Settings.
- The Settings entry should be discreet and visually secondary, not a prominent card or repeated label. It may list the relevant source/provider name(s) once in that location.
- Do not remove or alter the underlying data-provider integration, API requests, attribution obligations, or internal diagnostics. This is a presentation change only; preserve any legally or contractually required attribution in the permitted Settings location where applicable.
- Search the entire UI codebase for visible source/provider labels to ensure none remain elsewhere.

**Acceptance criteria:** No price-source names or source links appear anywhere in ordinary app screens; the source information is shown once, discreetly, in Settings.

### EDIT-006 — Remove the Alerts and Tips sections

**Purpose:** Simplify the app by removing the Alerts and Tips content areas that the user does not want.

**Requirements:**
- Remove the Alerts/هشدارها and Tips/نکته‌ها sections and their cards, headings, empty states, navigation entries, and related UI from the app.
- Remove any related placeholder or uncertain/unverified warning copy that belongs to these sections.
- Do not remove essential system errors, data-fetch failure feedback, security notices, or important operational messages needed to explain a real failure. The request is to remove the user-facing Alerts and Tips features/sections, not to make the app hide genuine errors.
- Clean up unused UI-only widgets/state after removal, but do not delete unrelated data or business logic.

**Acceptance criteria:** There are no Alerts or Tips sections, cards, headings, or navigation destinations left in the app; genuine essential error feedback still works.


### EDIT-007 — Noisy-glass section backgrounds, matte-plastic cards, and fixed base-layer color

**Purpose:** Establish a clear material distinction between the background behind the app's sections and the cards placed on top of it, while making theme changes affect card colors without recoloring the underlying base layer.

**Requirements:**
- Give the background/backdrop behind the app's sections a consistent **noisy-glass** appearance: a refined translucent glass-like surface with a subtle, fine-grain noise texture. The texture must be restrained, premium, and low-contrast; it must not look like visual static, dirt, or heavy grain.
- Cards must **not** use the same glass material. Give cards a distinct **matte-plastic** appearance: softly diffused, smooth, non-glassy surfaces with restrained depth, gentle highlights, and subtle shadows. Avoid transparent glass cards, strong blur-through, glossy/wet finishes, or excessive shine.
- Keep the underlying base/background color (the layer beneath the section surfaces and cards) **fixed and identical across every selectable theme**. Switching themes must not change this base color.
- Theme selection should change the **card colors** according to the selected palette. Preserve each theme's coordinated card color treatment, contrast, and readable text/icons. Do not recolor the fixed base layer when the theme changes.
- Keep the material distinction consistent across all app sections and all selectable themes. Do not change layouts, financial logic, navigation, or unrelated components as part of this material/color refinement.
- Implement the noise and surface effects efficiently: prefer a lightweight reusable texture/decoration and avoid costly per-frame rendering, excessive blur, or large unoptimized assets. Keep scrolling and transitions responsive.

**Acceptance criteria:**
- Every section uses the same fixed-color base layer, regardless of the selected theme.
- The section background visibly reads as subtle noisy glass.
- Cards visibly read as matte plastic, not glass; their colors change when the user switches themes.
- Theme switching changes card colors while leaving the underlying base color unchanged.
- The visual distinction is consistent across screens, with readable content and no noticeable performance regression.
- Verify all selectable themes and inspect the result on the app's actual UI; document any visual/device checks that could not be performed.

---

**Implementation and reporting rules for this edit queue:**
- Implement each edit in the existing Flutter project and keep the changes scoped to the requirements above.
- Before implementation, inspect the current code and identify the exact widgets/files involved; do not guess component names.
- After implementation, run relevant tests, static analysis, and an Android build where the environment permits. Test the carousel boundaries, repeated swipes, theme consistency, and responsive layouts.
- Update the active bug list in Section 8: remove only issues that are fully fixed and verified; add newly discovered unresolved issues immediately.
- Append a dated entry to Section 7 describing what changed, files/components touched, tests/builds actually run, their exact outcomes, and remaining issues. Never claim a test, device check, or FPS result that was not actually performed.
- Treat this section as the current source of truth for next-version edits. If the user later changes a requirement, replace the earlier conflicting instruction instead of accumulating contradictory versions.

## 7. AI change, error, and build log

**Important:** Append a new entry here after every development session. Record failures as carefully as successes. Do not silently omit an error because it was later fixed.

### 2026-12-14 — Glassmorphism visual direction recorded
- Recorded the user's design preference that the primary/important areas of ZARIX should have a frosted-glass appearance.
- Specified restrained translucent charcoal panels, subtle blur and borders, selective champagne-gold highlights, with legibility and clean hierarchy as priorities.
- Documentation only: no Flutter UI/source code or runtime behavior changed.
- No tests, builds, live API checks, or device checks were run.
- Next: when visual implementation begins, inspect existing theme and screen widgets, then apply the glass treatment consistently to the primary cards/panels without reducing readability.

### 2026-12-14 — Initial durable project handoff documentation
- Inspected the original ZARIX project brief supplied by the user.
- Inspected repository README, root pubspec, provider implementation, history repository, chart screen, settings screen, core test runner, and GitHub Actions APK workflow.
- Added this project context and AI handoff protocol to make product goals, current implementation, known gaps, and required reporting persistent across AI sessions.
- No application source code or runtime behavior changed.
- No tests, live API checks, Android device checks, or APK builds were run in this documentation-only session.
- Known blockers remain: NerkhAra provider is a stub; live provider behavior and CI build outcome have not been verified in this session.
- Next: inspect the latest GitHub Actions run and verify real market API responses before changing provider code.


### 2026-12-14 — Design requirements refined and documentation reconciled
- User finalized exactly five color palettes: Dark Gold (default), Light Gold, Midnight, Emerald, and Platinum. All share one design system; only colors change. Earlier provisional theme suggestions and duplicate clarification sections were removed from the active specification and from this log to prevent conflicting instructions.
- User confirmed restrained frosted glass for primary cards/panels. This specifically refines the original brief's general caution against unnecessary glass effects; do not apply glass indiscriminately to every control.
- User requires professional, purposeful, performant animations and distinct coin visuals based on verified references.
- Cross-checked the original uploaded brief, README, AGENTS.md, and PROJECT_CONTEXT.md. Kept the original product/market-data/calculator/build requirements, and recorded that the repository is currently public although the original brief requests private visibility. No visibility change was made.
- Updated README with a concise summary of current approved design requirements. Updated AGENTS.md with the rule that newer user corrections replace older active requirements.
- Documentation only: no application source code or assets changed. No tests, builds, live API checks, or device checks were run.
- Next: use the current requirements in Sections 1–2 as authoritative; inspect existing theme/state and coin-card UI before implementing.

## 8. Active bug list — unresolved issues only

> This section contains only issues that still need work or real-device verification. Resolved-and-verified bugs are removed from this active list; their historical resolution remains in Section 7. This section is intentionally separate from product requirements and the chronological log.

### BUG-002 — Verify update-install using stable signing identity
- **Status:** Signing configuration and CI builds are implemented; install-over-update on the user's device is not yet verified.
- **Affected area:** `tool/setup_android.sh`, `.github/workflows/build-apk.yml`.
- **Acceptance checks:** Install an APK from one run, then install a later APK over it without uninstalling; confirm app data/settings remain intact and Android accepts the signature.

### BUG-003 — Verify chart pull-to-refresh on device
- **Status:** History cache expiry, forced reload, and failure-retains-old-data behavior passed core tests. The chart screen's pull-to-refresh interaction still lacks a real-device verification.
- **Affected area:** `packages/zarix_core/lib/src/history.dart`, `lib/ui/screens/charts.dart`.
- **Acceptance checks:** Pull to refresh on the chart screen; confirm a history reload occurs, loading feedback is clear, the UI stays responsive, and the screen does not require an app restart.

### BUG-007 — Current UI does not meet approved visual design
- **Status:** Open; user opened the installed APK and explicitly reported that the UI is unattractive, cluttered, and poorly arranged. The supplied Home screenshot confirms that the current visual hierarchy/layout does not meet the latest requirements. CI success does not resolve this.
- **Affected area:** `lib/app/theme.dart`, `lib/ui/shell.dart`, `lib/ui/screens/*.dart`, `lib/ui/widgets/widgets.dart`, visual assets.
- **Acceptance checks:** Rebuild Home as a calm, spacious, premium screen with one dominant price panel, limited secondary quotes, grouped shortcuts, clear RTL hierarchy, restrained glass, and no crowded/repeated cards. Obtain actual device screenshots and review all six screens before closing.

### BUG-008 — App feels slow / interaction performance
- **Status:** Open; user-reported after installing and opening the current APK. Root cause is unknown and must be measured; do not assume blur or animation is the only cause.
- **Affected area:** App startup, navigation, screen/widget rebuilds, scrolling lists, image assets, BackdropFilter/blur, animations, market refresh, and main-isolate work.
- **Acceptance checks:** Capture profile/release-mode traces on a real Android device; identify and document bottlenecks; implement focused optimizations; verify smooth startup/navigation/scrolling, responsive taps during refresh, and no obvious jank after the visual redesign.

### GAP-001 — Verified currency, coin, and gold visual assets
- **Status:** Open. The current app does not yet provide the complete approved set of polished instrument visuals.
- **Affected area:** Market cards/rows and local visual assets.
- **Required assets:** Correct small flags for USD, EUR, TRY, and IRR/IRT; distinct verified-reference images for Emami, Bahar Azadi, half, quarter, and gram coins; a separate refined gold-specific symbol/image.
- **Acceptance checks:** Every asset is correct, visually consistent, optimized for Android, has documented provenance/licensing, and has a graceful fallback. No generic repeated coin image or inconsistent emoji rendering.

### Bug-list maintenance policy
- Keep this section limited to currently unresolved or not-yet-verified issues.
- Add newly discovered bugs/regressions promptly with an ID, affected area, observed evidence, status, and concrete acceptance checks. Distinguish user reports from independently reproduced facts.
- When a bug is fixed and verified, remove it from this active list and append a dated resolution record to Section 7 with changed files and exact test/build/device results. If implemented but not verified, keep it listed.
- Never mark an issue resolved merely because code was edited or CI compiled; require the appropriate regression, visual, or device verification.
- Do not erase historical resolution records. Clean active lists and historical audit records have different purposes.

### 2026-12-14 — Dedicated active bug tracker and issue lifecycle rules added
- Added a standalone `## 8. Active bug list — unresolved issues only` section to `PROJECT_CONTEXT.md`, separate from product requirements, architecture, and the general development log.
- Added five issues from the user's supplied Claude review: decimal comma/slash parsing; stable APK signing for updates; history cache/refresh; missing verified second provider; historical price-unit validation.
- Each item is explicitly labeled as reported and not independently reproduced/verified in this documentation session where applicable. Added affected areas, investigation notes, and acceptance checks.
- Added mandatory lifecycle rules: newly discovered bugs must be added promptly; fixed-and-verified bugs must be removed from the active list while their resolution remains in the historical log; implemented-but-unverified issues stay listed.
- Updated `AGENTS.md` so future AI coding sessions follow the same bug-list maintenance rules.
- Files changed: `PROJECT_CONTEXT.md`, `AGENTS.md`. No application source code changed.
- Tests, `flutter analyze`, widget tests, live API checks, device checks, and APK builds: **not run**. This was a documentation-only update.
- Next: inspect and reproduce BUG-001 first, add parser regression tests, then address chart refresh and history-unit validation.

### 2026-12-14 — BUG-001 parser fix implemented; verification pending
- Inspected `packages/zarix_core/lib/src/decimal.dart` and the dependency-free core test runner `packages/zarix_core/test/run.dart`.
- Updated `Dec.tryParse`: a lone comma is decimal unless it forms valid three-digit thousands grouping; valid grouped commas are removed. A single slash is accepted as a decimal separator only when unambiguous. Existing Persian/Arabic digit handling and Arabic decimal/grouping marks are retained.
- Added regression cases for Latin/Persian comma decimals, Latin/Persian slash decimals, grouped thousands, dot decimals, whitespace grouping, malformed grouping, and mixed/invalid separators.
- Files changed: `packages/zarix_core/lib/src/decimal.dart`, `packages/zarix_core/test/run.dart`, and this project log.
- **Verification:** Dart/Flutter test runner was not available in the current environment; tests, `dart analyze`, `flutter analyze`, widget tests, and APK build are **not run**. The fix is therefore marked implemented-but-unverified and remains in the active bug list.
- **Next:** Run `dart run test/run.dart` from `packages/zarix_core` in a Dart-enabled environment; then run `dart analyze` and inspect/fix any failures before marking BUG-001 resolved and removing it from the active list.

### 2026-12-14 — BUG-001 fractional precision regression coverage expanded
- Re-inspected the current decimal parser and dependency-free core test runner.
- Expanded the decimal arithmetic test with multi-digit fractions (3.7676, 367.456), exact addition/multiplication/division using those values, negative fractions, and very small values down to the supported 12th decimal place.
- Expanded parser tests for Latin and Persian fractional inputs, including 3.7676, 367.456, ۳٫۷۶۷۶, ۰٫۰۰۰۰۰۰۰۰۱, and 0.000000000001. Added explicit coverage that 367,456 is interpreted as valid thousands grouping (367456), while 3,7676 is interpreted as a decimal (3.7676).
- Files changed: packages/zarix_core/test/run.dart. The parser implementation in packages/zarix_core/lib/src/decimal.dart was not changed in this step.
- Local Dart execution: NOT RUN because Dart/Flutter are unavailable in this environment. The repository workflow .github/workflows/build-apk.yml is configured for both push and workflow_dispatch; the latest push should trigger CI, which will be checked separately. No test result is claimed yet.
- BUG-001 remains active as implemented-but-unverified until the core test job and analyzer pass.
- Next: inspect the GitHub Actions run for commit 9687f14b681391cf4866187673bc4f931c2d5c84; if tests pass, reconcile the bug list and record verified resolution. If they fail, inspect logs and fix the failing cases.


### 2026-12-14 — BUG-002 stable Android signing configured; verification pending
- Inspected the current GitHub Actions workflow and generated Android setup script.
- Updated `tool/setup_android.sh` to require all four signing secrets, decode the keystore into the ephemeral runner temp directory, write a restricted temporary `android/key.properties`, and configure both debug and release build types to use the same stable signing identity. Supports the generated Kotlin or Groovy Gradle app file.
- Updated `.github/workflows/build-apk.yml` to pass the four named GitHub Actions secrets to the Android setup step: `ZARIX_KEYSTORE_BASE64`, `ZARIX_KEYSTORE_PASSWORD`, `ZARIX_KEY_ALIAS`, and `ZARIX_KEY_PASSWORD`.
- Files changed: `tool/setup_android.sh`, `.github/workflows/build-apk.yml`, and this project log.
- The keystore and temporary signing properties are generated on the GitHub runner; neither is added to the repository.
- No local Flutter/Dart runtime is available here, so no local script execution, Gradle build, APK signature inspection, Android install/update test, or data-preservation test was run. CI outcome must be checked before calling this verified.
- Security note: the user pasted the Base64-encoded keystore content into the chat. Although the keystore is password-protected, treat this signing identity as exposed and rotate it before a production/public release. The user explicitly chose to continue with the existing key for this setup.
- BUG-002 remains active as implemented-but-unverified.
- Next: inspect the workflow run triggered by these commits, fix any Gradle/secret errors, then test installing a later APK over the earlier APK without uninstalling.

### 2026-12-14 05:46 (+03:30) — Mandatory timestamped AI notes before code changes
- User requirement: Before making any code change, every AI/developer must first write a short, clearly dated and timed note in the relevant explanatory/project notes describing what it is about to change, why the change is needed, and any known related errors or risks.
- The note must identify the author/agent (AI name or tool/session identity where known) and include the date and time with timezone. Use an unambiguous 24-hour timestamp; do not guess a time. If the exact time or timezone cannot be established, explicitly mark it unknown rather than inventing it.
- After the change, the same session must append a result note recording what actually changed, files affected, tests/builds actually run, their outcomes, and remaining errors or unresolved items. Keep the pre-change note and post-change record; do not overwrite or erase either.
- This is a documentation/workflow requirement. No application source code was changed in this session. No tests, analysis, or builds were run.
- Next: update the relevant explanatory note with a timestamped pre-change entry before each future code-edit session, then append its factual outcome after the work.

### 2026-12-14 06:58 (+03:30) — NerkhAra API verified; project handoff updated
- Read `AGENTS.md` and all of `PROJECT_CONTEXT.md`, including the full chronological log and active bug list, before editing documentation.
- Reviewed the repository tree (66 entries) and the current application/core source, provider/repository/models, history and calculator logic, screens/widgets, tests, Android setup script, pubspecs, and GitHub Actions workflow. No application source or runtime code was changed.
- Verified the official NerkhAra API documentation and live `index.json`; recorded endpoint templates, response envelope/fields, units, timestamps, methods, limits, attribution terms, history endpoints, and the 12 current ZARIX instrument-ID mappings in Section 2.
- Verified GitHub Actions run #27 (`49197244215`, commit `a08eab179485f0547c22536b2e2b7089c8e266cc`): Android setup succeeded; core tests passed; the live-check output reported NerkhAra `notConfigured (0)` and Iran Market `ok (12)`; `curl` fetched the NerkhAra bulk JSON and docs and uploaded artifact `api-samples` (ID `16711380249`). The live-check step is configured `continue-on-error`, so its green step conclusion is not proof of NerkhAra integration.
- The same workflow failed at `flutter analyze --no-fatal-infos`: two `pattern_assignment_not_local_variable` errors at `lib/ui/screens/calculator.dart:166`. Flutter widget tests and debug/release APK builds were skipped. No APK artifact was produced by this run. The job also emitted Node.js 20 deprecation and Node `punycode` / `url.parse()` deprecation warnings.
- Updated this file only: added the verified NerkhAra API contract and safe Dart integration instructions; corrected implementation status and priorities; reconciled BUG-003/004/005 with source/CI evidence; added BUG-006 for the analyzer failure and BUG-007 for the unimplemented approved visual design.
- Local Dart/Flutter commands, new provider tests, live Dart NerkhAra parsing, device tests, and APK builds in this documentation session: **not run**. No source implementation was attempted.
- Remaining work: fix BUG-006; implement and test the NerkhAra provider against a real captured fixture; verify fallback and history behavior; address BUG-003/005 and BUG-007; rerun CI and verify a release artifact before claiming APK readiness.


### 2026-12-14 08:00 (+03:30) — Claude build handoff completed; latest CI rechecked
- Re-read `AGENTS.md`, the complete `PROJECT_CONTEXT.md`, and `README.md`; re-inspected the current repository tree and the core provider/repository/model/history/calculator code, app state/theme, calculator and chart screens, widget tests, workflow, Android setup script, and pubspecs.
- Rechecked latest GitHub Actions run #28 (`49205954727`, commit `7873f0ddcff32a4257c64ad892a38926934324e7`). Android setup, dependency install, core tests, live-check step, NerkhAra sample download, and sample artifact upload succeeded. Live check still reports NerkhAra `notConfigured (0)` and Iran Market `ok (12)`. Analyzer failed with two `pattern_assignment_not_local_variable` errors at `lib/ui/screens/calculator.dart:166`; Flutter tests and debug/release APK builds were skipped. No APK artifact was created. Artifact `api-samples` ID `16714651292` was produced.
- Added `CLAUDE_HANDOFF.md` as an actionable execution brief covering product scope, all six screens and calculator modes, approved five themes/glass design, NerkhAra mapping and validation contract, provider fallback, bug priorities, security/signing constraints, full verification commands, and release APK acceptance. It explicitly instructs Claude to continue beyond the first analyzer fix and not claim unverified success.
- Updated `AGENTS.md` to direct full build/delivery tasks to the new handoff, while preserving `PROJECT_CONTEXT.md` as the authoritative specification/log/bug tracker. Updated `README.md` to link the handoff and correct the APK signing description. Updated this project context with the latest #28 CI evidence.
- Files changed: `CLAUDE_HANDOFF.md` (new), `AGENTS.md`, `README.md`, `PROJECT_CONTEXT.md`. No application source code changed.
- No Dart/Flutter commands, new tests, live Dart NerkhAra parsing, Android device checks, APK builds, or APK signature checks were run in this documentation session. The CI outcomes above are from the actual GitHub Actions log.
- Security reminder: the keystore Base64 was previously exposed in chat; treat it as compromised for public release and rotate only with explicit approval because changing it can break update installation. Repository visibility was not changed.
- Next: Claude should fix BUG-006 first, then execute the complete phased checklist in `CLAUDE_HANDOFF.md`, updating the bug list and log as it verifies each item.

### 2026-12-14 08:05 (+03:30) — Claude (Claude Code session 01AyXgZM4FfZXEmPVEqjbqrQ): pre-change note
- Read `AGENTS.md`, `CLAUDE_HANDOFF.md` and all of this file; checked CI run 49212993079 (failed only at BUG-006; core tests and live check passed).
- About to change: (1) BUG-006 converter swap; (2) NerkhAra provider and tests from the real sample in that run's log; (3) BUG-003 history refresh and BUG-005 history unit validation; (4) BUG-007 five palettes and frosted glass; (5) progress file `PROGRESS.md`.
- Known risks: Flutter is not available in the editing environment (GitHub Actions is the only analyzer/widget-test/APK check). NerkhAra `updated_utc` values have no time-zone suffix and must be read as UTC.
- A web (TypeScript) prototype I had started before reading these notes is parked on branch `web-prototype`; it is **not** part of main and does not supersede the Flutter decision.

### 2026-12-14 08:23 (+03:30) — Claude (session 01AyXgZM4FfZXEmPVEqjbqrQ): result of the pre-change note
- **Changed:** converter swap (BUG-006); `import Properties/FileInputStream` in the Kotlin signing snippet (debug build failed at `build.gradle.kts:50` in run 49213356856; signing identity unchanged); `NerkhAraProvider` with a real filtered fixture (BUG-004); history unit validation, 6-hour expiry and forced reload (BUG-003, BUG-005); source names removed from price cards, attribution kept at screen bottom and set to Iran Market on charts; five palettes and frosted-glass highlight panels (BUG-007); workflow prints the 12 NerkhAra items.
- **Commands and results:** core `dart analyze` no issues and `dart run test/run.dart` 26 passed (local, Dart 3.14.3). CI run 49213356856: analyze and widget tests passed, debug build failed. CI run 49213774483: success, live check NerkhAra ok (12) and Iran Market ok (12), `app-debug.apk` and `app-release.apk` (49.4MB) built. CI run 49214558378 (palettes and glass): success.
- **Resolved and verified:** BUG-001 (parser tests pass in CI), BUG-004, BUG-005 (history file `meta.currency` inspected: IRT for USD, USD for XAU; tests), BUG-006.
- **Not run:** device install, visual check, update-install, APK certificate inspection. The APK artifact could not be downloaded from the editing environment (storage host blocked).
- **Warnings:** GitHub reports Node 20 and `setup-java@v4` deprecations.
- **Still open:** BUG-002, BUG-003 (UI check), BUG-007 (visual check), GAP-001, full audit of the six calculator modes against the brief, screen-size and accessibility review. Repository is public and the old keystore Base64 was exposed in chat (unchanged).
- **Next:** install `app-release.apk` on the phone and report what looks or behaves wrong.

### 2026-12-14 08:31 (+03:30) — Claude (session 01AyXgZM4FfZXEmPVEqjbqrQ): pre-change note
- User asked for the final APK to be built and delivered, and allowed use of the configured signing secrets (identity unchanged).
- About to change CI only: verify APK signature/permissions, install and launch the release APK on an emulator, and publish it as a GitHub Release for `v*` tags. Risk: emulator steps can be slow or flaky; a failure blocks the release.

### 2026-12-14 08:57 (+03:30) — Claude (session 01AyXgZM4FfZXEmPVEqjbqrQ): result of the release pre-change note
- **Changed:** `.github/workflows/build-apk.yml` (APK verification, emulator smoke test, release on `v*` tags), new `tool/smoke_test.sh`, `PROGRESS.md`.
- **Verified in CI run 49218281621:** release APK `ir.zarix.zarix` 1.0.0 (versionCode 1), signed with certificate SHA-256 `9144492d…c299` (configured secrets, unchanged), permissions include INTERNET; installed and launched on an API 34 x86_64 emulator; all six tabs opened with live NerkhAra prices; no fatal or Flutter errors logged; reinstalling the same APK was accepted.
- **Note:** run 49216300728 passed although its taps never changed tabs; the test now requires the screen to change.
- **Error:** pushing tag `v1.0.0` from the editing session was refused (HTTP 403), so no GitHub Release exists yet. Publishing a release named `v1.0.0` in the GitHub web page will attach the APK.
- **Not run:** physical phone, update-install between two different builds (BUG-002), calculator interaction on a device, visual and scrolling check (BUG-007), chart pull-to-refresh (BUG-003).
- **Next:** user installs on a phone and reports problems.

### 2026-12-14 09:05 (+03:30) — Claude (session 01AyXgZM4FfZXEmPVEqjbqrQ): status update (documentation only)
- User asked for the repository to record the current state. Updated `PROGRESS.md` and this log; no code or workflow change.
- State: version 1.0.0 verified in CI run 49218281621 (artifact `zarix-apk`, ID 16718999820). No GitHub Release exists yet; waiting for the user to publish `v1.0.0` in the web page so the workflow attaches the APK.
- Do not add `[skip ci]` to the head commit before that release: the tag build would be skipped.
- Open: BUG-002, BUG-003, BUG-007, GAP-001, calculator audit, physical-phone test.


### 2026-12-14 (time not recorded) — Next-release design and performance requirements
- **Pre-change note:** About to revise the authoritative next-release specification in this file only. Reason: the user rejected the installed Home UI as cluttered, unattractive, and poorly arranged; additionally requested currency flags, gold-coin imagery, a gold-specific visual, and investigation/fixing of app slowness. Known risks: do not infer that blur/animation is the cause of lag; do not use unverified coin artwork; do not change financial logic or market-data behavior as part of a visual redesign.
- **Requirements added:** A complete minimal Luxury Glass visual direction; detailed composition for Home, Gold & Coins, Currencies, Calculator, Charts, Settings, and navigation; correct currency flag placement; distinct verified-reference images for each supported coin; a separate gold symbol/image; consistency and asset provenance rules; measured performance diagnosis and optimization; real-device screenshot and profile acceptance criteria; preservation of all five palettes and existing app functionality.
- **Current UI assessment:** The user supplied a screenshot from the installed APK and explicitly rejected its appearance. This is now recorded as an open UI defect (BUG-007), not as an accepted implementation of the design.
- **Performance report:** The user reports that the app feels slow. Root cause has not been measured; added BUG-008 and a mandatory profiling workflow rather than assuming animations or blur are responsible.
- **Active list cleanup:** BUG-001, BUG-004, BUG-005, and BUG-006 remain out of the active list because the previous development log records their fixes as verified. BUG-002 and BUG-003 remain active only for their outstanding device-level checks. BUG-007, BUG-008, and GAP-001 are active.
- **CI status checked:** GitHub Actions run #37 (ID `49220470069`) on the main branch completed with conclusion `success`. This is a workflow result only; it does not certify visual quality or real-device performance.
- **Files changed:** `PROJECT_CONTEXT.md` only. No application source code, assets, workflow, or runtime behavior changed.
- **Tests/builds/device profiling:** Not run in this documentation-only update.
- **Next:** Implement the Home screen redesign first, capture and inspect a real device screenshot, then proceed screen by screen. Profile the installed app in profile/release mode and record measured performance before/after optimization.


## Visual reference handoff — 2026-12-14
- Added `docs/design/GLASSMORPHISM_REFERENCE.md` as the detailed, authoritative visual implementation brief. It records the user's selected reference styles 2, 11, and 14; premium layered frosted glass; restrained integrated holographic reflections; six coordinated multi-color themes; screen-specific layouts; original asset/provenance rules; performance profiling; and actual-device visual acceptance criteria.
- Updated `AGENTS.md` to require every AI coding agent to read the visual reference brief before UI work.
- The selected reference projects are linked in the new document: Zhenya Kombarova's Glassmorphism Banking UI (Dribbble), Diana Larussa's Gold Investment App (Dribbble), and Cardex Wallet Liquid Glass (Behance). These are inspiration only; do not copy creator assets or designs verbatim.
- **Reference image file status:** The repository now contains the reference guide and direct source-page links, not downloaded binary image copies. No binary reference images were committed because the available GitHub file-writing route used for this update handled UTF-8 text only, and the runtime could not download external image bytes. Do not claim that image files were uploaded. Source pages remain directly accessible from the guide.
- **Code/assets/tests/build:** No application source code or app assets changed. No Flutter tests, APK build/install, screenshot review, or device performance profiling were run.
- **Next:** If the user supplies image files or an authorized image source is available, add permitted reference images under `docs/design/references/` with creator/source/licence attribution. Then implement the UI redesign according to the guide, starting with Home and preserving existing financial logic and features.


### 2026-12-14 — User-approved Purple theme added
- **Requirement update:** The user explicitly requested that the purple color direction from the uploaded glass reference be added to the theme choices. This supersedes the earlier five-theme count. The current approved set is six selectable palettes: Dark Gold (default), Light Gold, Midnight, Emerald, Platinum, and Purple.
- **Purple palette definition:** deep violet/plum foundations balanced with charcoal/graphite surfaces; subtle lavender/lilac-tinted glass and reflections; restrained champagne or soft-silver highlights; warm off-white text; semantic green/red remain distinct for market movement. Avoid neon, candy-like saturation, or an all-purple interface.
- **Unchanged:** all six themes share identical layouts, components, geometry, typography, spacing, glass treatment, assets, and motion. Theme switching changes coordinated color tokens only.
- **Reference:** `docs/design/Screenshot 2026-12-14 093938.png`; use it as inspiration for violet-tinted glass material, not as a screen/layout or exact palette to copy.
- **Documentation changed:** `PROJECT_CONTEXT.md` and `docs/design/GLASSMORPHISM_REFERENCE.md`. This is a specification update only; Flutter/Dart source code, app assets, tests, APK, and runtime behavior were not changed. No build or device test was run.
- **Next implementation requirement:** update theme definitions and Settings theme picker to expose all six options, then test Purple contrast/readability alongside Dark Gold and at least one other palette.

### 2026-12-15 00:50 (+03:30) — Claude (claude-sonnet-5-5): swipe lines and glass redesign, version 1.1.0
- **Pre-change note:** User request: gold, coin and currency prices each in their own single horizontal line; swiping left shows the next price; improve the whole UI towards the references; build 1.1.0 signed with the same key so it updates in place. This supersedes the earlier "one dominant panel plus secondary quotes" Home composition. Risk: Flutter is not available in the editing environment; GitHub Actions is the only analyzer, test, build and screenshot check.
- **Result:** new `lib/ui/widgets/price_line.dart` (swipe lines, finger-left = next) and `instrument_icon.dart` (painted flags; abstract gold/coin badges, not real coin art); glass panels, coloured backdrop, floating navigation; one-line chip rows; theme swatches; Purple theme; version 1.1.0+2; a swipe widget test; emulator profile pixel_6 and a swipe in the smoke test. CI runs on branch `ui-swipe-lines` (last: 49401465645) passed analyze, tests, debug/release build, signature check and emulator smoke test; screenshots reviewed. Release certificate SHA-256 `9144492d...0c299`, identical to the previous main build.
- **Not verified:** physical phone, performance measurement (BUG-008), update-install on the user's device (BUG-002), visual approval by the user (BUG-007). Currency flags of GAP-001 are done; verified coin images are not.
- **Delivery:** the session may not push tags (HTTP 403), so no `v1.1.0` release was created. Pushes to `main` now publish the verified release APK to the `apk-download` branch. The leftover temporary branch `ci-screens` could not be deleted from the session.

### 2026-12-21 12:54+ (+03:30, from the user's message time) — Claude (claude-sonnet-5-5, session 01AyXgZMj62HwmtQHfvBpeBY): pre-change note for version 1.2.0
- Read `AGENTS.md`, `CLAUDE_HANDOFF.md`, `PROGRESS.md`, `README.md` and all of this file. User asked to build the next version, signed with the same original key (the four existing GitHub secrets; `tool/setup_android.sh` signing block stays untouched).
- Inspected `lib/` (theme, shell, home, markets, charts, calculator, settings, widgets, price_line), `test/app_test.dart`, the workflow and `tool/`. `grep` finds no Alerts or Tips section in the UI, so EDIT-006 needs no removal; the only related text is the calculator's stale-price notice (a real data warning, kept).
- About to change (branch `release-1.2.0`): EDIT-001 centred, larger, endless carousel with fade and a prominent Home item; EDIT-002 custom pill selectors, switch/button/input/snackbar themes; EDIT-003 remove the gradient disc behind the hero price card; EDIT-004 drop `BackdropFilter` blur, add `RepaintBoundary`, request the highest display refresh rate via the generated `MainActivity`; EDIT-005 provider names and links only in Settings; EDIT-007 one fixed dark base with a cached noise-glass layer, matte-plastic cards, card colours from the palette. Version 1.2.0+3.
- Known risks: Flutter is not available in the editing environment, so GitHub Actions is the only analyzer, widget-test, build and emulator check. 120 FPS cannot be measured in CI (emulator). NerkhAra's terms ask for attribution where its figures are shown; EDIT-005 is the user's explicit decision to show it only in Settings. The Home item moves to the middle of the bar; tab indexes are unchanged.

### 2026-12-21 (+03:30) — Claude (claude-sonnet-5-5, session 01AyXgZMj62HwmtQHfvBpeBY): result of the 1.2.0 pre-change note
- **Changed** (branch `release-1.2.0`, commit "feat: version 1.2.0 UI refresh"): `lib/app/theme.dart` (fixed base view `onBase()`, `onCardTheme`, themed switches, buttons, inputs, snackbar), `lib/ui/widgets/widgets.dart` (matte-plastic `Panel`, noisy-glass `Backdrop` with a cached tiled noise image, pill `Choices`, discreet `Attribution`), `lib/ui/widgets/price_line.dart` (endless centred carousel, fade and scale, bigger cards, gradient disc removed, `RepaintBoundary`), `lib/ui/shell.dart` (custom bottom bar, Home larger and in the middle, tab indexes unchanged, accessibility labels "برگه N از ۶" kept for the smoke test), `lib/ui/screens/{home,markets,calculator,charts,settings}.dart` (provider names removed everywhere except one small Settings footer), `tool/setup_android.sh` (generated `MainActivity` asks for the highest refresh rate at the current resolution), `pubspec.yaml` (1.2.0+3), `test/app_test.dart` (wrap-around test, base-colour-per-theme test).
- **Signing:** the signing block of `tool/setup_android.sh` and the four secrets were not touched. CI verified the release APK certificate SHA-256 `9144492dbbb30481b7501806a346c10c38e17ecd11d0106586f4a064ded0c299`, identical to the earlier builds, so it installs over 1.1.0.
- **CI run 50770270334 (branch `release-1.2.0`): success.** Core tests passed; live check NerkhAra ok (12) and Iran Market ok (12); `flutter analyze` "No issues found"; `flutter test` passed; debug and release builds passed; APK `versionCode 3`, `versionName 1.2.0`; emulator smoke test "Smoke test passed" (installed, launched, all six tabs opened, update-install accepted).
- **Not run / not verified:** physical phone; visual review of the new look (the CI screenshots could not be downloaded here, the artifact host is blocked); measured frame rate on any device, so 120 FPS is **not** verified; update-install over a real 1.1.0 (BUG-002); fast repeated swipes on a device.
- **Notes:** (1) EDIT-005 shows NerkhAra only in Settings by the user's explicit decision, although its published terms ask for the name and link where its figures are shown. (2) Light Gold now has an ivory card on the same dark base as every theme, by design of EDIT-007; text outside cards uses fixed light colours.
- **Still open:** BUG-002, BUG-003, BUG-007 (needs the user's visual approval), BUG-008 (needs a profile on a device), GAP-001 (real coin images), calculator audit.
- **Next:** install `ZARIX-1.2.0.apk` from the `apk-download` branch, look at all six screens and the six themes, and report anything wrong.

### 2026-12-21 13:45 (+03:30, approx.; from the user's message time 13:24 plus work time) — Claude (claude-sonnet-5-5, session 01AyXgZMj62HwmtQHfvBpeBY): pre-change note for version 1.3.0
- **User feedback on 1.2.0 (reported, not reproduced here):** the new background looks broken ("ترکیده") and has a bug; the cards disappear after switching pages until they are moved; the user wants the background removed and replaced by a glass-like Windows 11 background, the whole UI redesigned in the style of Windows 11 ("خیلی شیک و خفن", look at references), the bottom bar reduced to five items with Home in the middle, and tapping any price to open that instrument's page with its chart there (so the Charts tab goes away). These instructions supersede the noise texture of EDIT-007 and the Charts tab; the fixed base colour (same in every theme) and palette-coloured cards stay.
- **References used:** Microsoft Learn pages on Windows 11 materials (Mica is the opaque, tinted base layer under controls; Acrylic is for transient surfaces), geometry (control radius 4 px, overlay radius 8 px; larger radii here for touch) and typography (type ramp Caption 12, Body 14, Subtitle 20, Title 28, Title Large 40); the user's own glass references in `docs/design/`.
- **About to change (branch `release-1.3.0`, version 1.3.0+4):** remove the noise image and its painter; add a smooth Mica-style base made of plain gradients (no image, no shader tiling); Fluent-style cards; five-item floating bar with Home in the middle (tab indexes become Home 0, Gold 1, Currencies 2, Calculator 3, Settings 4); instrument page with chart opened from any price card or row (the old chart screen becomes that page); Windows 11 Settings-style rows; a minimum opacity on carousel cards so they can never vanish; tests and the emulator smoke test updated from six to five tabs.
- **Risks:** Flutter is not available here, so GitHub Actions is the only analyzer/test/build check; the vanishing-card cause is not reproduced, the fix is defensive; visual quality cannot be reviewed from CI.

### 2026-12-22 (+03:30) — Claude (claude-sonnet-5-5, session 01AyXgZMj62HwmtQHfvBpeBY): result of the 1.3.0 pre-change note
- **Changed:** `lib/ui/widgets/widgets.dart` (noise image and painter removed; plain-gradient Mica `Backdrop`; Fluent `Panel`; new `SectionTitle`, `SettingRow`), `lib/app/theme.dart` (base colour constant `0xFF1B1A1F`), `lib/ui/widgets/price_line.dart` (card opacity 0.5 to 1 so a card cannot vanish, tap opens the instrument page, new card layout), `lib/ui/screens/instrument.dart` (new; replaces `charts.dart`, which was deleted), `lib/ui/shell.dart` (five tabs: Home 0, Gold 1, Currencies 2, Calculator 3, Settings 4; Home in the middle; taskbar-style marker; semantics "برگه N از ۵"), `lib/ui/screens/{home,markets,settings}.dart`, `test/app_test.dart`, `tool/smoke_test.sh`, `pubspec.yaml` (1.3.0+4).
- **Errors on the way (all fixed):** CI run 50776353965 failed `flutter test` (unbounded height in the Home shortcut rows, fixed with `IntrinsicHeight`); run 50896693421 failed on a test text that did not exist; run 50897117539 failed because `pageBack` found no back button (an explicit `BackButton` was added and the test taps it).
- **CI run 50897530873 (branch `release-1.3.0`): success.** `flutter analyze` "No issues found", `flutter test` passed, debug and release builds passed, release APK certificate SHA-256 `9144492dbbb30481b7501806a346c10c38e17ecd11d0106586f4a064ded0c299` (same as earlier builds), versionCode 4, versionName 1.3.0, emulator smoke test passed.
- **Not run / not verified:** physical phone; any visual review (CI screenshots cannot be downloaded here); the user's report that cards vanish after switching pages was not reproduced, the fix is defensive and unverified on a device; measured FPS; update-install over a real earlier build (BUG-002).
- **Superseded:** the noise texture of EDIT-007 and the Charts tab; the fixed base colour and palette-coloured cards of EDIT-007 remain.
- **Next:** the user installs `ZARIX-1.3.0.apk`, checks the background, the five-item bar, the instrument page and whether cards still disappear, and reports.

