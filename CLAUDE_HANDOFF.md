# ZARIX — Claude Build & Completion Handoff

> **Purpose:** This is the execution brief for completing the existing ZARIX application and delivering a tested Android release APK. It supplements, and never replaces, `PROJECT_CONTEXT.md`. Read `AGENTS.md` and the complete `PROJECT_CONTEXT.md` first. The latest user-approved requirements in those files take precedence over old chat summaries or assumptions.

## 0. Assignment — build the existing app to completion

Work directly in this repository. Do not stop after reviewing the project, writing a plan, or fixing only the first analyzer error. Implement the missing functionality, improve the UI to the approved design, run tests, resolve regressions, and produce a verified release APK.

Use small, logical commits. After each phase, continue to the next phase unless a genuine blocker requires a user decision. If the context/session is running out, commit the safe completed work and leave a precise next-step entry in `PROJECT_CONTEXT.md`; do not claim completion.

**Final deliverable:** a working, polished, Persian RTL Android app and a verified `app-release.apk` artifact from GitHub Actions or a local release build. Do not report success until the artifact is present and verified.

## 1. Read first / source of truth

1. Read `AGENTS.md` completely.
2. Read `PROJECT_CONTEXT.md` completely, especially product requirements, NerkhAra API contract, current implementation status, priority list, change/error log, and active bug list.
3. Read this file.
4. Inspect the current branch, latest commit, source tree, and latest GitHub Actions run. The repository may have changed since this handoff was written.
5. The latest explicit user decision wins. Do not resurrect superseded designs or ask the user to repeat information already documented.

## 2. Current verified starting point (2026-12-14)

- Repository: `abolfazlheydari35-oss/zarix`, branch `main`.
- Current source architecture: Flutter/Dart app in `lib/`; pure-Dart financial/data layer in `packages/zarix_core/`; Android setup script `tool/setup_android.sh`; CI workflow `.github/workflows/build-apk.yml`.
- Current declared app version: `1.0.0+1`. Do not change application ID, package identity, or signing identity without a clear reason and approval.
- Latest checked commit at handoff preparation: `7873f0ddcff32a4257c64ad892a38926934324e7`.
- Latest checked CI run: [Run #28](https://github.com/abolfazlheydari35-oss/zarix/actions/runs/49205954727), run ID `49205954727`, commit above. It **failed**.
- In run #28: Android setup, dependency install, core tests, live-check step, NerkhAra sample download, and sample artifact upload succeeded. The live-check output reported `NerkhAra: notConfigured (0)` and `Iran Market (TGJU): ok (12)`. The NerkhAra HTTP response was downloaded, but the Dart provider remains a stub.
- Run #28 failed at `flutter analyze --no-fatal-infos` with two `pattern_assignment_not_local_variable` errors at `lib/ui/screens/calculator.dart:166`. Flutter widget tests and debug/release APK builds were skipped. **No APK was produced by run #28.**
- The latest `api-samples` artifact for run #28 is artifact ID `16714651292`. Inspect/download it if needed; do not rely only on a truncated console excerpt.
- The previous run #27 failed at the same analyzer error. Do not treat repeated CI failure as resolved.
- Local Dart/Flutter/device commands in the handoff-preparation session: not run. Use CI or a real Flutter environment for verification.

## 3. Product to deliver

ZARIX is a premium, uncluttered Persian-language Android market companion for Iranian gold, coins, and currencies. It is informational, not investment advice.

### Required app sections

Keep the existing six-tab structure and make every tab work:

1. **Home:** clear overview of available validated prices, movement/freshness/time, and shortcuts.
2. **Gold & Coins:** 18K, 24K, mesghal, Emami, Bahar Azadi, half, quarter, gram coin, and international XAU. Never show invented or invalid prices.
3. **Currencies:** USD, EUR, TRY, and correct Toman/Rial handling. Maintain exactly 1 Toman = 10 Rial.
4. **Smart Calculator:** all six functional modes below.
5. **Charts:** genuine available historical daily closes; no fake/interpolated data and no claim of intraday/live charts.
6. **Settings:** five themes, Toman/Rial display, automatic refresh, manual refresh, source status/attribution, privacy, and app information.

### Six calculator modes — acceptance required

A. Currency conversion among USD, EUR, TRY, Toman, and Rial where rates exist. Include conversion direction swap and correct unit math.
B. “How much gold can I buy?” — budget in Toman, Rial, USD, EUR, or TRY; choose 18K/24K; return grams and clearly state exclusions such as making fee/tax.
C. “What is my gold worth?” — weight, gram/mesghal, purity; return Toman and supported conversions to Rial/USD/EUR.
D. Current gold/coin/XAU reference values, with conversions only when required rates exist.
E. Purchasing-power comparison — amount versus supported currencies and 18K/24K gold weight.
F. Jewelry estimate — weight, purity, making fee, seller profit, configurable tax, and separate raw-gold/making/profit/tax/final breakdown. Label it an estimate; do not hardcode a legal tax rate or present it as an official invoice.

Use the existing fixed-point `Dec` financial arithmetic. Never parse formatted UI strings or use binary floating-point for money calculations. Invalid/missing prices must show a clear unavailable/error state, not crash or fabricate a result.

## 4. Approved visual design — do not reinterpret

- Premium Fintech, simple, refined, uncluttered, consistent.
- Exactly five selectable color palettes:
  - **Dark Gold** — default; deep charcoal/black, champagne gold, warm white.
  - **Light Gold** — ivory/cream, white, gold.
  - **Midnight** — deep navy, soft gold.
  - **Emerald** — deep emerald, warm gold.
  - **Platinum** — graphite, silver/platinum.
- One shared component/layout system. Changing a theme changes **colors only**; not layout, component structure, typography, spacing, shape, blur, or animation behavior.
- Apply restrained **frosted glass** to primary price cards and prominent panels: subtle translucency, gentle blur, fine low-contrast borders, palette-aware tint. Do not blur every control. Preserve contrast and scrolling/render performance.
- Professional, light, purposeful motion for navigation, price/chart updates, theme changes, and calculator feedback. No excessive glow, heavy gradients, clutter, or animation that hides/delays prices.
- Full Persian RTL, Vazirmatn, Persian digits, Jalali dates where appropriate. Keep symbols USD/EUR/TRY/XAU clear.
- Coins must not all use one generic image. Use distinct coin visuals only when based on verified references and lawful assets; otherwise use clearly illustrative, non-deceptive visuals and document the limitation. Never label an invented graphic as an authentic coin photograph.

### Source display preference

The user does not want provider names/logos/links repeated on every price card. Keep the price itself visually dominant and the per-card source label out of the way. However, preserve each quote's timestamp and meet NerkhAra's published attribution requirement: add a **small, unobtrusive source name/link at the bottom of every screen that displays its prices**, plus a fuller source list/status in Settings. Do not hide required attribution only in Settings. Avoid provider logos and large source banners.

## 5. Market data — approved provider order and verified NerkhAra contract

**Primary:** NerkhAra  
**Fallback:** Iran Market (TGJU)

Official docs: https://nerkhara.com/en/api/  
Bulk latest: https://nerkhara.com/api/v1/latest.json  
Index: https://nerkhara.com/api/v1/index.json  
Single item: `https://nerkhara.com/api/v1/latest/{id}.json`  
History: `https://nerkhara.com/api/v1/history/{id}.json` or `.csv`  
Iran Market: https://iran-market.github.io/ (current quotes: `data/latest-toman.json`)

The official NerkhAra docs/index and a real bulk JSON response have been inspected. The index confirms these current ZARIX mappings:

| Instrument | NerkhAra ID | Expected unit |
|---|---|---|
| USD | `usd` | IRT |
| EUR | `eur` | IRT |
| TRY | `try` | IRT |
| Gold 18K | `gold-18k` | IRT |
| Gold 24K | `gold-24k` | IRT |
| Gold mesghal | `gold-mesghal` | IRT |
| Emami coin | `coin-emami` | IRT |
| Bahar Azadi coin | `coin-bahar-azadi` | IRT |
| Half coin | `coin-half` | IRT |
| Quarter coin | `coin-quarter` | IRT |
| Gram coin | `coin-gram` | IRT |
| XAU | `xau` | USD |

### Implementation requirements

- Implement `NerkhAraProvider.fetch()` in `packages/zarix_core/lib/src/providers.dart`; do not leave `ProviderNotConfigured`.
- Make **one** bulk `latest.json` request per refresh, using the existing injectable HTTPS fetcher pattern. Parse the root `items` array by exact `id`; do not make 12 independent requests.
- Response root includes `api`, `generated_utc`, `attribution`, `documentation`, root `stale`, and `items`. Each item may include `id`, `unit`, `price`, `change_pct`, `updated_utc`, `stale`, `sources`, `spread_pct`, `method`, `as_of`, page/history metadata. Optional fields can be null or absent.
- Use `updated_utc` as quote market time. `generated_utc` is file generation time, not the item's market quote time. Set `fetchedAt` from the actual fetch clock.
- `IRT` means toman in this API; ZARIX's local internal quote unit is toman. `USD` is USD. Never treat `USDT` as USD. Reject unexpected units.
- Use positive numeric prices, valid timestamps, future-time checks, timestamp-age checks, per-item stale flag and root stale status. Null `change_pct` is allowed; it does not invalidate an otherwise valid price. Reject malformed or implausible data safely.
- For each mapped quote set `sourceId: 'nerkhara'`, exact instrument, price, optional change, UTC market time, actual fetch time, and stale/review metadata.
- Add a captured fixture from the real API sample in `packages/zarix_core/test/fixtures/`, with endpoint and retrieval timestamp recorded. Do not check in HTML documentation or enormous unfiltered payloads if a minimal faithful JSON fixture suffices.
- Tests must cover all 12 IDs, partial/missing items, null optional values, malformed JSON, unsupported units, USDT rejection, invalid/future timestamps, stale root/item flags, numeric/string number handling if the real schema permits it, and source/time preservation.
- Repository selection must use NerkhAra first and Iran Market for missing, failed, or stale primary quotes. Select one whole quote from one provider; never average or combine fields from providers. If both valid quotes differ above the existing 3% review threshold, set `needsReview` on the selected quote. Keep per-quote provenance.
- NerkhAra documents a 10-minute rebuild cadence; keep normal automatic refresh at 10 minutes and manual refresh rate-limited (existing minimum 60 seconds). Handle HTTP 429/timeouts without loops or crashes.
- Keep Iran Market functioning as fallback; don't remove it.
- Do not replace historical chart source with NerkhAra in this first provider implementation. Keep history separate until its schema and unit behavior are independently validated.
- The API is documented as free/no key. Do not add a secret, paid plan, external backend, or key to the APK.
- NerkhAra terms require attribution and quote-read time. Preserve a small visible source link on price screens and full source info in Settings.

## 6. Required implementation phases

### Phase 1 — Restore a clean build baseline
1. Inspect current code and latest CI, then fix BUG-006 in `lib/ui/screens/calculator.dart:166`. Replace the illegal record-pattern assignment to State fields with a normal temporary-variable swap inside `setState`.
2. Run `flutter analyze --no-fatal-infos`; fix all analyzer errors (do not suppress them).
3. Run core tests and Flutter widget tests. Preserve/fix tests; do not delete tests to make CI green.

### Phase 2 — Complete market data
1. Implement NerkhAra provider and fixture-based tests.
2. Verify repository fallback, freshness, source attribution, and discrepancy flags.
3. Update live check to report each provider's status/count and per-instrument coverage/freshness without printing secrets.
4. Test offline, malformed, missing, stale, partial, 429, and timeout cases. Network live checks may be optional in CI; deterministic fixture tests must gate builds.

### Phase 3 — Financial correctness and history
1. Run existing decimal parser tests for comma/slash/fractional values; resolve BUG-001 only after tests pass.
2. Fix BUG-003 history cache invalidation/reload so chart refresh actually reloads history and updates UI; add deterministic tests.
3. Fix BUG-005 only after inspecting actual Iran Market history JSON schema. Validate its unit/currency before normalizing. Do not guess or silently divide/multiply by ten.
4. Audit all six calculator modes against Section 3 and test edge cases, precision, missing rates, invalid input, and Toman/Rial invariants.
5. Never hardcode jewelry tax law; keep user-configurable and label estimate.

### Phase 4 — Finish visual system and screens
1. Implement five persistent/selectable themes in shared state/settings; Dark Gold is default. Theme selection changes colors only.
2. Implement restrained performant glass panels for important cards.
3. Refine all six screens with responsive spacing, typography, hierarchy, empty/loading/offline/error states, and accessibility/touch targets.
4. Keep source attribution subtle but visible on price screens and list provider details in Settings.
5. Add distinct coin visuals only with verifiable reference/licensing; no fake claims.
6. Add widget tests for theme switching/persistence, navigation, key prices, settings, and calculator interactions.

### Phase 5 — Android, signing, CI, and delivery
1. Inspect Android setup and workflow before editing. Keep the existing application identity and signing behavior unless a verified defect requires a change.
2. GitHub Actions currently expects these secrets (names only; never print values): `ZARIX_KEYSTORE_BASE64`, `ZARIX_KEYSTORE_PASSWORD`, `ZARIX_KEY_ALIAS`, `ZARIX_KEY_PASSWORD`. Do not request or expose their values in chat or commit them.
3. The signing keystore's Base64 material was previously pasted into chat. Treat that signing identity as exposed; recommend generating/rotating to a new keystore before public production distribution. Do not silently rotate it or break update compatibility. Explain and obtain approval before changing the signing identity.
4. Run full checks: core test runner, `flutter analyze --no-fatal-infos`, `flutter test`, debug APK build, release APK build.
5. Inspect APK artifact presence, size, package/application ID, version, signing certificate, and installability. Where possible test update-install over the previous signed build without uninstalling and confirm local preferences/data persist.
6. Fix workflow problems rather than marking steps `continue-on-error` to hide required failures. Only external live-provider checks may be non-blocking if fixture tests gate provider correctness.
7. Upload and verify the release APK artifact. Provide the exact Actions run/artifact link and concise install steps. Do not say it is ready if any required step failed or artifact is absent.

## 7. Bugs currently open at handoff

Track each in `PROJECT_CONTEXT.md`; do not close an issue without passing acceptance checks.

- **BUG-001:** decimal comma/slash and fractional parsing was changed and test coverage expanded, but verification is pending.
- **BUG-002:** persistent debug/release signing configured, but signature and update-install compatibility are unverified.
- **BUG-003:** history cache has no invalidation; chart refresh doesn't reload history.
- **BUG-004:** NerkhAra endpoint is reachable but its Dart provider is unimplemented; only Iran Market is currently supplying quotes.
- **BUG-005:** historical JSON parser does not validate currency/unit metadata; inspect actual schema before changing normalization.
- **BUG-006:** Flutter analyzer fails at calculator.dart:166 due to record-pattern assignment to State fields. Reproduced in CI run #28.
- **BUG-007:** five themes and frosted-glass panels are approved but not implemented.

Newly discovered bugs must be added to the active list with evidence and acceptance checks. When fixed and verified, remove from active list and append a historical resolution entry.

## 8. Required commands / verification checklist

Run from repository root unless noted:

```bash
flutter pub get
cd packages/zarix_core
dart pub get
dart run test/run.dart
dart run tool/live_check.dart
cd ../..
flutter analyze --no-fatal-infos
flutter test
flutter build apk --debug
flutter build apk --release
```

Also verify:
- No committed secrets or signing files.
- All source prices retain source ID and actual market timestamp.
- Toman/Rial conversion is exact.
- Missing/invalid/stale quotes never display as current.
- No fake history or fake prices.
- All six tabs and six calculator modes work.
- All five themes persist and retain identical layout.
- Glass panels remain readable and performant.
- Attribution is present and unobtrusive.
- APK artifact exists and can be installed/updated.

## 9. Session closeout — mandatory

Before ending:
- Update `PROJECT_CONTEXT.md` implementation status, priorities, active bug list, and chronological log.
- Update this handoff only if the execution brief itself changes; do not duplicate the whole progress log here.
- List exact changed files, commits, commands, test/build outcomes, warnings/errors, and unverified checks.
- State the exact next task if not complete.
- Never say “done”, “build passed”, or “APK ready” without evidence.
