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
