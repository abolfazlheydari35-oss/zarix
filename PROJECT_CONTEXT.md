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
Candidate sources in the original brief:
- Primary candidate: NerkhAra documentation at https://nerkhara.com/en/api/ and candidate endpoint https://nerkhara.com/api/v1/latest.json
- Backup candidate: Iran Market at https://iran-market.github.io/
- Candidate Iran Market files: `data/popular.json`, `data/latest-toman.json`, and `data/symbols.json` in the project's GitHub Pages repository.

Rules:
- Verify actual responses, field names, symbols, units, timestamps, and TRY availability. Documentation examples alone are not proof.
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
- `packages/zarix_core/lib/src/providers.dart`: provider interfaces, HTTPS fetch, price validation, Iran Market mapping, and NerkhAra provider.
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
1. **NerkhAra is not implemented.** `NerkhAraProvider.fetch()` currently throws `ProviderNotConfigured`. Its source comment explicitly says it must not be implemented until the real response has been inspected. The CI workflow attempts to download an API sample and documentation, but both commands are marked `continue-on-error`; this does not prove that the endpoint is reachable or correctly understood.
2. **Live market reliability is not yet proven.** Iran Market mapping has a checked-in fixture and test expectations, but current provider availability, timestamps, symbols, units, coverage (especially TRY), and freshness must be checked against actual current responses before release.
3. **History is daily-close data.** There is no intraday history in the inspected implementation. Do not imply charts are live or intraday. Availability varies by instrument.
4. **Visual/runtime verification remains necessary.** Reading UI code does not establish that the app looks correct on a real Android device or across screen sizes.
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

1. Check latest CI workflow result and whether the debug/release APK artifacts were produced.
2. Verify live Iran Market response and its symbol/unit/timestamp coverage; particularly confirm TRY and all intended instruments.
3. Inspect and, only with verified schema, implement NerkhAra or explicitly decide/document that it remains disabled and Iran Market is the supported source.
4. Audit every calculator mode and compare behavior to the original brief.
5. Validate charts/history coverage and clearly label unavailable instruments/ranges.
6. Run tests, static analysis, and device/screen-size checks; fix all material defects.
7. Review privacy, repository visibility, permissions, and secret exposure.
8. Produce and verify a release APK; document installation and known limitations.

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
- **Status:** Open — reported by the latest external code review; not independently reproduced in this session.
- **Affected area:** `packages/zarix_core/lib/src/history.dart`, `HistoryRepository`, and chart refresh/pull-to-refresh wiring in `lib/ui/screens/charts.dart`.
- **Reported behavior:** History is retained in memory without an effective expiry/invalidation path, so refresh actions and pull-to-refresh may continue showing old chart data until the app is closed.
- **Required investigation/fix:** Trace repository cache lifetime, refresh callbacks, and UI state updates. Add a controlled history cache policy and explicit invalidation/reload path. Ensure refresh actually fetches or reloads data and updates the chart without requiring app restart.
- **Acceptance checks:** Tests prove cached data is reused within its intended lifetime, expired/invalidated data is reloaded, refresh updates visible chart state, and failures retain safe/clearly stale data rather than fabricating values.

### BUG-004 — Only one functioning market-data provider is available
- **Status:** Open — consistent with the previously documented NerkhAra stub; provider availability still requires live verification.
- **Affected area:** `packages/zarix_core/lib/src/providers.dart` and `packages/zarix_core/lib/src/repository.dart`.
- **Reported behavior:** Iran Market is currently the only functioning provider; `NerkhAraProvider.fetch()` remains unconfigured. If Iran Market is unavailable, there may be no independent fallback. Cross-provider comparison/review status cannot work as intended with only one source.
- **Required investigation/fix:** Inspect an actual NerkhAra response and verify schema, symbols, units, timestamps, access conditions, and coverage before implementing it. Do not guess fields or claim it is a valid fallback based only on documentation. If it cannot be verified, keep it disabled and clearly document the limitation.
- **Acceptance checks:** Provider mapping and fallback tests use verified fixtures; live checks confirm current coverage where possible; source and timestamp remain attached to each quote; disagreement/abnormality is flagged without silently blending provider values.

### BUG-005 — Historical chart prices do not validate their currency unit
- **Status:** Open — reported by the latest external code review; not independently reproduced in this session.
- **Affected area:** `packages/zarix_core/lib/src/history.dart` and historical data mapping/normalization.
- **Reported behavior:** Current quotes reportedly validate Rial/Toman units, but historical chart values do not consistently validate units. If the source changes units, chart values could be wrong by a factor of ten without a visible error.
- **Required investigation/fix:** Trace the historical source schema and normalization path. Validate/normalize the unit for each historical series using verified source metadata; reject or mark unknown-unit data unavailable rather than guessing.
- **Acceptance checks:** Add tests for Rial, Toman, unknown/missing unit, and unit changes across responses. Verify chart values are normalized consistently with current quotes and never silently shift by 10x.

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
