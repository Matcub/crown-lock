# Crown Lock

An Apple Watch game where you crack combination locks by feel. Turn the
Digital Crown, feel for the tick, and tap the dial to set each number. The
iPhone app is the companion: your vault of cracked locks, stats, achievements
and settings.

## How it plays

- **Turn the Crown slowly.** Far from a number the dial is silent. Close to
  one you feel light ticks.
- **Find the stronger tick.** Exactly on the real number the tick is firmer.
  Tap the dial to set it, then find the next number.
- **Watch out for decoys.** From level 21, some numbers are decoys. Their
  ticks feel the same on the way in; only on the number itself does the real
  one tick stronger. Tapping a decoy costs a strike, and three strikes lock
  you out.
- **Beat the clock.** From level 36 there's a time limit.

## Features

**Apple Watch**
- An endless campaign across 100 tiers, from Tin and Silver through Diamond
  to the Vault, which never ends. Difficulty rises until level 211, then
  stays at its hardest.
- A daily lock that follows your level, with streaks. One missed day per week
  is covered by an automatic streak freeze.
- A tutorial, practice mode (no timer or strike limit) and replays of any
  cracked level for a better time. Retries always get a new combination.
- Optional sound effects and watch face complications.

**iPhone**
- The vault of every lock you've cracked, grouped by tier.
- Stats with charts of your crack times and daily times.
- Achievements for level milestones, cleared tiers and daily streaks, with a
  celebration when new ones arrive from the watch.
- Daily reminders, plus a "streak rescue" nudge on evenings a streak would end.
- Share your daily result (spoiler-free).
- Home Screen and Lock Screen widgets.

Progress syncs between the watch and iPhone with WatchConnectivity.

## Requirements

- Xcode 26 or later (built with Xcode 27)
- iOS 18 and watchOS 11 or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`

## Building

The Xcode project is generated from `project.yml`, so change that rather
than the project file.

```bash
xcodegen generate
open CrownLock.xcodeproj
```

Set your own team in `project.yml` (`DEVELOPMENT_TEAM`) and change the
`com.mateypetkov` bundle prefix if you're signing with a different account.
Run the `CrownLock` scheme on an iPhone that's paired with an Apple Watch;
the watch app and widgets are embedded in it.

### Free Apple accounts

- Apps signed with a free account stop opening after 7 days and need to be
  installed again. Progress is kept.
- iCloud backup needs a paid Apple Developer Program team. It's switched off
  by default; the steps to turn it on are in `project.yml`.
- App Groups (used by the widgets) work with a free account.

## Tests

The game logic in `Shared/` is covered by unit tests: the difficulty curve,
lock generation, tiers, streaks and freezes, achievements, reminders, sync
merging and widget content.

```bash
xcodebuild test -project CrownLock.xcodeproj -scheme CrownLock \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Project layout

| Folder | What's in it |
|---|---|
| `Shared/` | Game rules, progress, sync, reminders and achievements, used by every target |
| `Watch/` | The watch app: the dial, the game, practice, replay and sounds |
| `iOS/` | The iPhone app: vault, stats, charts, achievements and settings |
| `Widgets/` | Watch complications and iPhone widgets (one codebase, two extensions) |
| `Tests/` | Unit tests |
| `Tools/` | Scripts that generate the app icon and the sound effects |

The sound effects are generated, not recorded. To rebuild them:

```bash
swift Tools/MakeSounds.swift
```

## Credits

Built together with [Claude Code](https://claude.com/claude-code),
Anthropic's coding assistant.
