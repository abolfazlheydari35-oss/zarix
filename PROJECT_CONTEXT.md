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


### 2026-12-14 — Themes, professional motion, and illustrated coin cards requested
- User wants exactly five selectable color palettes. The five current palettes are defined in the latest "Theme count clarified" requirement below. Earlier three-theme suggestions are superseded and must not be used or retained as active options. Theme changes update colors only; the single design system remains unchanged.
- User also wants professional animations throughout key interactions. Use purposeful, polished motion for navigation/transitions, card and chart updates, theme switching, and calculator feedback. Keep animations smooth, restrained, consistent, and performant; respect reduced-motion/accessibility preferences where practical. Avoid decorative motion that delays tasks or makes financial figures hard to read.
- User wants coin prices presented with a visual of each coin's own recognizable/original design, rather than generic identical coin icons. Plan individual visual assets/cards for each supported coin type (Emami, full Bahar Azadi where applicable, half, quarter, and gram coin), matching the correct real coin design and clearly pairing the image with its name, verified price, unit, source, and update time. Do not invent coin artwork or imply a generic illustration is an authentic coin. Verify the correct design/reference for each coin before adding assets; use properly sourced/licensed imagery or create clearly labeled original illustrations based on verified references.
- These are product/design requirements only. No UI source code or assets were changed in this session; no tests, builds, live API checks, or device checks were run.
- Next: inspect the existing theme/state and market-card components; propose/implement a theme system and motion guidelines, then add verified individual coin visuals without changing price-data logic.


### Theme clarification — one consistent design system, palette-only variants
- Clarification from the user: all themes retain exactly the same overall visual style, layout language, glassmorphism treatment, component shapes, typography hierarchy, spacing, and animation behavior. "Themes" means **color palettes only**, not different design styles or UI layouts.
- Use one shared design system. Theme changes may alter coordinated background/surface/text/accent/status/chart colors, but must not redesign components or change the app's visual identity.
- All themes preserve the same frosted-glass character and component styling; adapt glass tint/border/shadow colors to the selected palette while keeping content readable.
- The three palette examples originally mentioned in this clarification were provisional and are superseded by the definitive five-palette list below.


### Five approved color palettes — current and authoritative
1. **Dark Gold:** charcoal/near-black with champagne gold.
2. **Light Gold:** ivory/cream and white with gold.
3. **Midnight:** deep navy with soft gold.
4. **Emerald:** deep emerald green with warm gold.
5. **Platinum:** graphite with silver/platinum accents.
- These are the only five theme choices currently approved. Do not add a sixth or present earlier provisional theme sets as active options.
- Exact color values may be tuned during visual implementation, but the palette identities and count remain five unless the user explicitly revises them.
- Apply palette tokens consistently to backgrounds, frosted-glass surfaces, text, borders, accents, positive/negative indicators, charts, and navigation. Preserve accessibility and contrast.


### 2026-12-14 — User clarification: later changes replace earlier requirements
- User explicitly clarified that when they give a new instruction changing a previous requirement, update the active specification by replacing/removing the superseded requirement, rather than accumulating contradictory old and new options.
- Applied here: removed the earlier three-theme palette examples as active requirements. The active requirement is exactly five palettes, listed in "Theme count clarified" above. Do not offer the old three as an additional set or preserve them as active alternatives.
- General rule: maintain one authoritative current requirement per decision. When a user revises it, edit the old requirement/log summary to mark it superseded and update the current specification. Preserve historical audit information only where needed, clearly labeled as superseded; never let historical notes conflict with the current active spec.
- No application code/assets changed. No tests/builds run.


### 2026-12-14 — Documentation consistency audit and cleanup
- Re-read the complete current `PROJECT_CONTEXT.md`, `AGENTS.md`, and `README.md`; inspected the repository file tree to identify the maintained project documents.
- Found historical theme notes that repeated provisional three-theme examples after the user had explicitly finalized five palettes. Reworded the historical entry as superseded and consolidated the active rules into one authoritative theme-system section.
- Current design decisions now state: exactly five palettes (Dark Gold, Light Gold, Midnight, Emerald, Platinum); all share one fixed layout/component/typography/spacing/animation system; only colors change; frosted-glass treatment remains consistent; Dark Gold is the default unless the user changes it.
- Kept professional restrained animations and individual verified coin visuals as active requirements. No coin design is to be presented as authentic without a verified reference.
- Documentation only; no application source code, assets, or runtime behavior changed. No tests, builds, live API checks, or device checks were run.
- Remaining limitation: this audit covered maintained project documentation and repository file inventory, not every implementation source file or the original prompt attachment in the user's chat history. Existing implementation still needs separate code-level review before UI work.
- Next: use this consolidated specification as the sole active design requirement when inspecting and implementing the UI.


### 2026-12-14 — Original brief cross-check
- Rechecked the original uploaded ZARIX brief against the maintained repository documents after the user requested a contradiction-free specification.
- Reconciled the original brief's general "avoid unnecessary glass effects" direction with the user's later, more specific request: frosted glass is intentionally used for primary cards/panels only, not every control.
- Reconciled the original Premium Dark Fintech direction with the later five-theme decision: Dark Gold is the default; the other four are palette-only variants of the same visual system.
- Reconciled the original generic "theme preference" requirement with exactly five approved palettes. The user-approved current specification takes precedence over older generic wording and provisional assistant examples.
- The original brief allows multiple frameworks, but the inspected repository is already Flutter/Dart; the current project rule remains to preserve that working base unless a concrete technical reason for migration is demonstrated.
- The original brief asks for a private GitHub repository, while the repository metadata currently reports public visibility. This is a real unresolved configuration mismatch; visibility was not changed in this audit. Ask/obtain explicit approval before changing repository access.
- The original uploaded brief is a source attachment and was not modified. Its generic requirements are interpreted through the newer, more specific decisions in this file.
- No application code/assets changed. No tests/builds/live API checks/device checks were run.
