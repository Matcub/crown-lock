# Debt

<!-- Written by /apple:debt. Each run appends a Trend row; backlog items are
     marked done, never deleted. -->

**Measured:** 2026-12-07 · **Scope:** whole app (reviewed by hand; see below)
**Platforms:** iOS 18+ / watchOS 11+

**In plain words:** The code is small (about 2,000 lines) and mostly tidy. The
real problems are one sync bug that can wipe progress and the lack of any
automated tests. Lint and commit counts couldn't be measured: `swiftlint` isn't
installed and the folder isn't a git repository.

## By Area

Not measured. `swiftlint` 0.65.1 is now installed, but `debt-measure.sh`
reported all zeros because SwiftShip's rule files (`~/.claude/swiftship-skills/*/rules/swiftlint.yml`)
are missing, so none of the debt rules ran. The priority formula also needs
git history (`git init`).

SwiftLint's default rules (style only, not counted as debt) found 27 items:
15 `identifier_name` (short names like `i`, `c`, `n`), 9 `line_length`,
2 `trailing_comma`, 1 `implicit_optional_initialization`.

Largest files instead:

| File | Lines | Note |
|------|-------|------|
| Shared/ProgressStore.swift | 278 | Saving, watch sync, iCloud and reminders in one type |
| Watch/LockGameView.swift | 150 | Playing screen, status bar and result screen in one view |
| Watch/LockGame.swift | 146 | Fine |
| iOS/SettingsView.swift | 141 | Fine |

## Other Signals

- **Design debt score:** not measured (no `.planning/CODEBASE.md`, no design system). The app is small and uses system styles plus `TierStyle` colors.
- **Concurrency warnings:** 0. A clean `xcodebuild` on 2026-12-07 with Swift 6 strict concurrency.
- **Tests:** none. There's no test target. The checks run so far (difficulty curve, milestones, merge) were one-off scripts.
- **Coverage ratchet:** not set up.
- **Slow tests:** not measured yet (no tests).

## Live bugs found by reading

1. **A fresh install wipes progress on the other device.** New progress gets
   `epoch = .now`, so it beats any older save in `GameProgress.merged(with:)`.
   Reinstalling or replacing the watch, or deleting and reinstalling the
   iPhone app, sends empty progress that the other device adopts. Reproduced
   with a script: 40 levels went to 0 on both sides.
   Fix: never-saved progress uses `.distantPast`; only `reset()` uses `.now`.
2. **Retrying uses the same combination.** "Try again" rebuilds `LockGame`
   with the same `LockSpec`, so the pins you already found stay put. Dailies
   can be retried without limit, which makes streaks easy to keep. This is
   a design choice, not a crash.

## Backlog

| # | Area | Work | Safety net | Status |
|---|------|------|------------|--------|
| 1 | Shared/GameProgress | Fix fresh-install wipe (bug 1) | Characterization tests for `merged(with:)` first | done 2026-12-07 |
| 2 | Shared (logic) | Add a unit-test target: LockRules curve, Achievement milestones, GameProgress merge and streaks, DayKey | — | done 2026-12-07 (35 tests) |
| 3 | Shared/Achievement | Derive "Maximum Security" (211) from `LockRules` instead of hard-coding it | Tests from #2 | done 2026-12-07 |
| 4 | Shared/ProgressStore | Split into extension files (watch sync, iCloud); no behavior change | Tests from #2 | done 2026-12-07 |
| 5 | Watch/LockGameView | Move the result screen into its own view file | Build + previews | done 2026-12-07 |
| 6 | Tooling | `git init`, install `swiftlint`, rerun `/apple:debt` for real numbers | — | git and swiftlint done; rule files still missing (update the SwiftShip plugin) |
| 7 | Shared/LockSpec | Neighbouring levels shared combinations (374 of 1,000); retries reused the combination | Test added first | done 2026-12-07 |
| 8 | Everywhere | 32 default SwiftLint findings | Tests from #2 | done 2026-12-07 (0 left) |

**Frozen:** none (no git history to tell).

## Trend

| Date | Design | Size | Concurrency | Practices | Design debt % | Baseline violations |
|------|--------|------|-------------|-----------|---------------|---------------------|
| 2026-12-07 | not measured | not measured | 0 build warnings | not measured | not measured | no baseline |
| 2026-12-07 (after fixes) | not measured | not measured | 0 build warnings | 0 default SwiftLint findings | not measured | no baseline |
