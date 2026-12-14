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

### Themes, motion, and coin visuals — current approved requirements
- Use exactly **five selectable color palettes**: **Dark Gold** (default; charcoal and champagne gold), **Light Gold** (ivory/cream, white and gold), **Midnight** (deep navy and soft gold), **Emerald** (deep emerald and warm gold), and **Platinum** (graphite and silver/platinum).
- All five palettes use one identical design system. Theme selection changes colors only; it must not change page layouts, component designs, typography, spacing, shapes, glass treatment, or animation behavior.
- Keep the same restrained frosted-glass treatment across all five palettes. Apply it mainly to important price cards and prominent panels, not indiscriminately to every control. Adjust glass tint, borders, surfaces, text, accents, chart colors, navigation, and positive/negative market indicators to each palette while preserving contrast.
- Use professional, smooth, purposeful, lightweight animations for navigation, card/chart updates, theme transitions, and calculator feedback. Motion must not delay tasks, obscure financial values, or reduce performance; respect reduced-motion preferences where practical.
- Give each supported coin type its own distinct visual based on a verified reference for that coin. Do not use one generic coin image for all types or imply an invented illustration is an authentic coin. Pair each image with the correct instrument name and verified price/source/update metadata. Confirm asset licensing/source before use.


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

## 6. Current priority order

1. Fix the current `flutter analyze` failure (BUG-006), reproduced again in CI run #28, and rerun CI; do not attempt to claim an APK until analysis, tests, and both builds complete.
2. Implement `NerkhAraProvider` from the verified bulk response contract in Section 2; add a real captured fixture and complete mapping/validation tests for the 12 target IDs.
3. Verify NerkhAra-to-Iran-Market fallback, per-quote provenance, stale handling, disagreement flags, and current live coverage.
4. Fix and test history cache invalidation/refresh and historical unit validation (BUG-003 and BUG-005).
5. Audit every calculator mode and compare behavior to the original brief.
6. Implement the approved five color palettes and restrained frosted-glass treatment; verify on Android screen sizes.
7. Run full tests, static analysis, live checks, and device/screen-size checks; fix all material defects.
8. Review privacy, repository visibility, permissions, and secret exposure.
9. Produce and verify a release APK; document installation and known limitations.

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

> **This section is deliberately separate from product requirements, architecture notes, and the general development log.** It is the live list of bugs that still need work. Remove an item from this active list as soon as its fix is implemented and verified. Keep a brief dated record of the fix and its verification in Section 7 so the history is preserved without leaving resolved bugs in the active list.

### BUG-001 — Decimal comma is misread as a thousands separator
- **Status:** Fix implemented — verification pending. The parser and regression tests were updated, but Dart tests could not be executed in this environment.
- **Affected area:** `packages/zarix_core/lib/src/decimal.dart` and every calculator input parsed through `Dec.tryParse`.
- **Reported behavior:** A value such as `3,5` may be parsed as `35` instead of `3.5`. The review also reports that `3/5`, a decimal notation used by some Persian users/keyboards, is rejected. This can materially distort weight, making-fee, and seller-profit calculations.
- **Implementation:** A lone comma is now treated as a decimal separator unless it forms valid three-digit thousands grouping; valid comma grouping is removed before parsing. A single slash is accepted as a decimal separator only when no other decimal/grouping separator is present. Persian/Arabic digits, Arabic decimal/grouping marks, whitespace grouping, dot decimals, and scientific notation remain supported by the parser.
- **Regression tests added:** `3,5`, `۳,۵`, `3/5`, `۳/۵`, valid grouped thousands, grouped thousands with dot decimals, whitespace grouping, malformed grouping, ambiguous mixed separators, and ordinary invalid input.
- **Acceptance checks:** Added to `packages/zarix_core/test/run.dart`. Must run the core test runner and confirm the financial calculator parses the expected values before removing this item from the active list.

### BUG-002 — New debug APK may not install as an update over the previous APK
- **Status:** Fix implemented — verification pending. The workflow now supplies the four GitHub Actions secrets to Android setup, and both debug and release APKs are configured to use the same persistent upload key. A successful CI build and install-over-update test are still required.
- **Affected area:** `.github/workflows/build-apk.yml` and Android signing configuration.
- **Reported behavior:** GitHub Actions may generate a different debug signing key on each fresh runner. An APK signed with a different key cannot update an already installed APK with the same application ID; users may have to uninstall the old app and lose local app data/settings.
- **Implementation:** `tool/setup_android.sh` now requires the four signing secrets, decodes the keystore into the ephemeral GitHub runner temp directory, writes a permission-restricted `android/key.properties`, and configures the same signing identity for both debug and release build types. `.github/workflows/build-apk.yml` passes `ZARIX_KEYSTORE_BASE64`, `ZARIX_KEYSTORE_PASSWORD`, `ZARIX_KEY_ALIAS`, and `ZARIX_KEY_PASSWORD` into that setup step. The keystore and properties file are generated only on the runner and are not committed. Do not silently change application ID or signing identity.
- **Acceptance checks:** Confirm the workflow succeeds with the configured secrets; verify debug and release APK signatures use the configured certificate; build two APKs from separate workflow runs and verify the second installs as an update over the first while preserving app data. No signing/build/update verification has been completed yet.

### BUG-003 — Chart history does not refresh during the app session
- **Status:** Confirmed by source inspection; runtime reproduction still pending.
- **Affected area:** `packages/zarix_core/lib/src/history.dart`, `HistoryRepository`, and chart refresh/pull-to-refresh wiring in `lib/ui/screens/charts.dart`.
- **Evidence:** `HistoryRepository.load()` memoizes results in `_memory` with no expiry/invalidation API. The chart screen's `Page` pull-to-refresh calls `AppState.refresh()` for current quotes; it does not clear/reload its history future. Thus the reported stale-history behavior is supported by the current code path, though no device/runtime reproduction was performed in this session.
- **Required fix:** Add a controlled history cache policy and explicit invalidation/reload path. Ensure refresh actually fetches or reloads data and updates the chart without requiring app restart.
- **Acceptance checks:** Tests prove cached data is reused within its intended lifetime, expired/invalidated data is reloaded, refresh updates visible chart state, and failures retain safe/clearly stale data rather than fabricating values.

### BUG-004 — Only one functioning market-data provider is available
- **Status:** Open — NerkhAra's HTTP endpoint and API schema are verified, but the Dart provider is still unimplemented.
- **Affected area:** `packages/zarix_core/lib/src/providers.dart`, `packages/zarix_core/lib/src/repository.dart`, and provider tests.
- **Evidence:** The bulk endpoint returned HTTP success in GitHub Actions run #27 and a real JSON sample was logged/artifacted. The same run's live check printed `NerkhAra: notConfigured (0)`; source inspection confirms `fetch()` still throws `ProviderNotConfigured`. Iran Market returned 12 usable quotes in that run.
- **Required fix:** Implement the verified mapping contract in Section 2; add fixture-based tests for all target IDs, units, timestamp/stale handling, partial/malformed responses, and source provenance. Then verify primary/fallback selection and live results. Do not mark resolved merely because the endpoint is reachable.
- **Acceptance checks:** Provider mapping and fallback tests use verified fixtures; live checks confirm current coverage where possible; source and timestamp remain attached to each quote; disagreement/abnormality is flagged without silently blending provider values.

### BUG-005 — Historical chart prices do not validate their currency unit
- **Status:** Confirmed by source inspection; source-schema/runtime impact still needs verification.
- **Affected area:** `packages/zarix_core/lib/src/history.dart` and historical data mapping/normalization.
- **Evidence:** `HistoryRepository.parse()` reads only `data[].t` and `data[].close`; it does not inspect or validate currency/unit metadata. The current Iran Market history response schema and whether it supplies unit metadata must be checked before selecting the correct normalization strategy.
- **Required fix:** Verify the historical source schema, then validate/normalize each series using explicit source metadata; reject or mark unknown-unit data unavailable rather than guessing. Add tests for Rial, Toman, unknown/missing unit, and unit changes.
- **Acceptance checks:** Add tests for Rial, Toman, unknown/missing unit, and unit changes across responses. Verify chart values are normalized consistently with current quotes and never silently shift by 10x.


### BUG-006 — Flutter analyzer rejects converter swap assignment
- **Status:** Confirmed by GitHub Actions run #27; open.
- **Affected area:** `lib/ui/screens/calculator.dart:166`.
- **Evidence:** Runs #27 (`49197244215`) and #28 (`49205954727`) failed `flutter analyze --no-fatal-infos` with two `pattern_assignment_not_local_variable` errors at line 166, columns 46 and 52. The expression assigns a record pattern to the State fields `from` and `to`; Dart only permits that pattern assignment for local variables.
- **Required fix:** Replace the record-pattern assignment with a normal `setState(() { final temp = from; from = to; to = temp; })` block (or another analyzer-approved equivalent). Re-run analyzer and all relevant tests; verify the converter swap still works.

### BUG-007 — Approved five-palette / frosted-glass design is not implemented
- **Status:** Confirmed by source inspection; open.
- **Affected area:** `lib/app/theme.dart`, `lib/app/state.dart`, `lib/ui/screens/settings.dart`, and `lib/ui/widgets/widgets.dart`.
- **Evidence:** The current theme model defines only `ZarixColors.dark` and `ZarixColors.light`; Settings exposes a binary dark-theme switch. The shared `Panel` widget uses a solid `c.card` Material surface and has no blur/translucency implementation. This does not yet meet the approved five palettes or restrained frosted-glass requirements in Section 2.
- **Required fix:** Implement the five approved color palettes in one shared design system; theme selection must change colors only. Apply restrained frosted-glass treatment to primary price cards/prominent panels, preserve contrast/performance, and add UI/state tests plus Android visual checks.

### Bug-list maintenance policy
- Keep this section limited to **currently unresolved** bugs. Do not leave fixed/verified bugs here.
- As soon as a new bug, failed check, or material regression is discovered, add it here promptly with an ID, affected area, observed evidence, status, and acceptance checks. Clearly distinguish reproduced facts from reports or hypotheses.
- When a bug is fixed and the fix is verified, remove it from this active list in the same documentation update and append a dated resolution entry to Section 7, including files changed, tests/commands and exact results. If a fix is implemented but not verified, do not remove it; mark it as fixed-but-unverified until verification succeeds.
- Never erase the historical record of a discovered or resolved issue from Section 7. The active bug list and historical log serve different purposes.
- Do not silently rewrite an issue's meaning or mark it resolved merely because code was edited; require a passing regression check or a clearly documented reason verification is impossible.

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
