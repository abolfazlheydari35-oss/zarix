# Instructions for AI coding agents working on ZARIX

Before doing any work, read `PROJECT_CONTEXT.md` completely. It contains the product specification, verified architecture, implementation status, known gaps, priority list, and a mandatory chronological change/error log.

## Non-negotiable rules
- ZARIX is a Persian RTL Android financial-market app. The final deliverable is a verified installable APK, not just generated source code.
- Inspect existing code before changing it. Preserve useful work; do not rebuild or migrate without a concrete reason.
- Treat `PROJECT_CONTEXT.md` as persistent project memory, but verify important claims against current code and CI because code may have changed since the document was updated.
- Never invent prices, API schemas, units, symbols, timestamps, tax rules, test outcomes, or build success.
- Keep financial logic in `packages/zarix_core`; keep UI in `lib`.
- Add/update tests for meaningful logic changes. Run relevant checks and report exact outcomes.
- Do not expose secrets or change repository visibility. Do not add paid services or mandatory backends without explaining and obtaining approval.
- Avoid destructive changes and unnecessary dependencies.
- Do not claim a release APK exists until the release build succeeded and the artifact was verified.

## Required end-of-session documentation
At the end of every session that inspects, edits, tests, or attempts a build:
1. Append a dated entry to the **AI change, error, and build log** in `PROJECT_CONTEXT.md`.
2. List inspected and changed files.
3. Explain what changed and why; if nothing changed, explicitly say so.
4. Record commands actually executed and their real results.
5. Record every error, warning, failed test, unavailable endpoint, and unverified item. Mark anything not run as **not run**.
6. State remaining issues and the next concrete task.
7. Never delete or rewrite previous log entries.

When starting a new session, read the log first and continue from the latest verified state rather than assuming the previous AI finished its task.


## Requirement revision and supersession
- Keep one authoritative current specification for every user decision.
- When the user changes or corrects a prior requirement, update the existing active requirement in `PROJECT_CONTEXT.md`; do not merely append a new conflicting option.
- Remove or clearly mark superseded suggestions as inactive. Historical log entries may remain for audit purposes, but must explicitly say they are superseded and must never be treated as current requirements.
- Before implementing, check the latest user clarification and current specification. The latest explicit user instruction takes precedence over older notes and examples.

## Active bug list maintenance (mandatory)
- Keep the dedicated **Active bug list — unresolved issues only** in `PROJECT_CONTEXT.md` separate from product requirements, architecture notes, and the general change/error log.
- Whenever a new bug, regression, failed check, or material defect is discovered, add it to that active list promptly. Include an ID, affected files/area, evidence, status, and concrete acceptance checks. Label unverified reports as reports; never present them as reproduced facts.
- When a bug is fixed **and verified**, remove it from the active list and append a dated resolution record to the historical log in `PROJECT_CONTEXT.md`, including changed files and exact test/build results. If implemented but not verified, keep it listed as fixed-but-unverified.
- Never leave resolved bugs in the active list, and never erase their historical resolution record. Do not mark an issue resolved just because code was edited.
- Before ending each session, reconcile the active list against the work actually completed and append the required session log entry.


## Claude execution handoff
- When the user asks to finish/build/deliver ZARIX, read `CLAUDE_HANDOFF.md` after reading this file and the complete `PROJECT_CONTEXT.md`.
- Treat `CLAUDE_HANDOFF.md` as the actionable execution checklist; `PROJECT_CONTEXT.md` remains the authoritative product specification, verified architecture, chronological record, and active bug tracker.
- Do not stop at a plan or the first build fix: continue through implementation, tests, UI completion, and verified release APK unless a genuine approval-dependent blocker remains.

## Approved visual design reference
- Before changing any UI, read `docs/design/GLASSMORPHISM_REFERENCE.md`. It records the user's selected visual references (2, 11, 14), premium frosted-glass and restrained holographic material requirements, six coordinated multi-color palettes, screen-by-screen direction, visual asset rules, performance requirements, and real-device acceptance sequence.
- The user explicitly rejects cheap/simple blur-card styling, clutter, excessive neon, and monochromatic themes. Midnight must be a coordinated navy/charcoal/gold/warm-white palette, not all blue.


## Current theme count
- The current approved selectable theme set is **six**: Dark Gold (default), Light Gold, Midnight, Emerald, Platinum, and Purple. Purple was added by explicit user approval on 2026-12-14.
- Treat older historical notes mentioning five themes as superseded; do not implement a five-theme picker.
