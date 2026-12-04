# ClawBar

A native macOS port of Enhed's Windows widget clawd-usage-winwidget 1.3.0: a menu bar item with the Claude
session %, and a floating widget where the pixel mascot Clawd lives over a time-of-day sky. Behaviour follows the
original unless README.md's "Differences from the original" says otherwise; when in doubt, the original's source
wins. Before changing how something behaves or looks, read it in `docs.local/` (git-ignored, may be absent):
`original/` is the 1.3.0 PowerShell source, read as data and never executed; `port-spec/` describes its modules.
For what is left from upstream, or whether a feature is ported, read `upstream-features.md` (one row per upstream
feature and its status); when a feature lands or a review moves on, update its rows and run
`swift docs.local/parity-table.swift`, which rebuilds README's parity table.

A change is one branch, named from its title (`extract-the-probe-schedule-into-a-pure-dataengine`), squash-merged
to `main` by PR; it leaves the version alone. Releases are cut from `main` by the `release` skill
(`.claude/skills/release/`), which bumps it.

## Toolchain

- The package builds with the Command Line Tools alone: no `xcodebuild`, `actool`, string catalogs or XCTest
  (tests use Swift Testing). Shipped targets carry no resources either, since `Bundle.module` breaks in the
  hand-assembled .app: strings are the Swift tables in `Sources/ClawBarShared/I18n/`.
- Their SwiftUI lacks its macro plugin, so `@State`, `@Entry`, `@Animatable` and `#Preview` do not compile. State
  lives in `@Observable` classes (that macro works) passed into views; environment values use a hand-written
  `EnvironmentKey` (see `uiScale` in `Sources/ClawBar/Views/Metrics.swift`).

## Rules

- Every value the modules pass each other is a type in `Sources/ClawBarShared/`; each other target owns one concern
  and exports only its entry points. The libraries depend on `ClawBarShared` alone, except `ClawBarAnimation`, which
  composes `ClawBarClawd`, `ClawBarSky` and `ClawBarScenes` through their entry points, and `ClawBarCard`, which
  composes `ClawBarPresenter` and `ClawBarAnimation` the same way.
- Before naming a type or writing about the data, the moving side or the card, read `GLOSSARY.md`: the words for
  probe, data snapshot, data engine, latch, recipe, snapshot mode (the `--snapshot` render, not a data snapshot),
  animation tick, animation engine, animation frame, card engine, action, app engine, play area, theme palette, theme
  pattern, scene, part, region and role, and the ones to avoid.
- `AnimationEngine`, `AppEngine`, `CardEngine`, `ClawdEngine`, `DataEngine`, `RunnerEngine`, `SceneEngine`, `SkyEngine`,
  `SkyInfo` and `WidgetPresenter` are pure: time, time zone and randomness arrive as inputs (`SeededRandomSource` in
  tests), and statics are `let`. `CommandRecipes` carries out the `DataEngine` commands that reach processes, the
  network and disk, one recipe each, and returns their answer events; `DataController` (Tasks, the error log,
  `onChange`) and `--diagnose` (one pass at one instant, until a tick asks for nothing) are its two adapters.
  `CardEngine` composes `WidgetPresenter` and `AnimationEngine` for every caller: the live app drives it with the wall
  clock, `SystemRandomSource` and the pointer, while `--snapshot` and `ScenarioRun` (behind `--record` and the tests)
  use a virtual clock and a seeded generator, with no pointer. `LaidOutCard` is the one place the card engine's output
  reaches the views: a driver syncs it after touching the engine. `AppEngine` says what every action does, what a loaded
  or reloaded config changes and when the position is written; `AppController` only carries out its effects.
- The `ClawBar` target is MainActor by default: Timer and notification blocks run inside `MainActor.assumeIsolated`.
- Regular expressions are statics built with `Rx.make` (`Sources/ClawBarShared/Rx.swift`).
- Calendars come from `Calendar.gregorian(in:)` (`Sources/ClawBarShared/CalendarZone.swift`), so none falls back to
  the machine's zone.
- The original rounds half to even (`[int]`, `[byte]`, `[math]::Round`): use `.rounded(.toNearestOrEven)`.
- Comments say why, in one line where one suffices.

## Safety

Tests run against fake executables, fixtures and a temporary `AppPaths(root:)`, and drive the login item through a
fake `LoginItemService`, so `SMAppService` never runs in a test. `claude update` runs only against the fake `claude`
in tests, since a real run updates the user's Claude Code. Live sessions are read from `<pid>.json` alone; the `*.key`
files beside them in `~/.claude/sessions/` are secrets and stay unopened. Recent sessions also take a title and the
last prompt from each transcript's end and its first 64 KB: that text lives in the data snapshot only and is never logged, dumped
(`--dump-state`, `--diagnose` print counts) or written to disk. A session id or a folder from a transcript reaches a
shell or AppleScript only as `SessionTerminal` passes it: the id checked as a UUID, the folder as an argument.

## Checking a change

- `swift build && swift test`; no CI runs them. When codesign fails after an interrupted build, delete the `*.cstemp`
  it left in `.build/out/Products/Debug/*.xctest/Contents/MacOS/` and build again.
- Anything visible: `.build/debug/ClawBar --snapshot <dir>` renders every widget state in both languages at three
  sizes, the menu bar item, each Settings tab, and the menus and Settings pages as text; open the PNGs to look.
- Probes: `.build/debug/ClawBar --diagnose` runs the engine once against the real `claude` and network, through the
  app's recipes; its `log:` lines are what error.log would get.
- The running app: start `CLAWBAR_HOME=<any dir> .build/debug/ClawBar` in the background; with no mode the binary
  is the app and never exits. Without `CLAWBAR_HOME` it runs on the user's real files, or, when the installed app is
  running, only tells it to show its widget and exits. `--dump-state` and `--command <cmd>` reach the copy on the
  same `CLAWBAR_HOME`; `--command quit` ends it.
- `scripts/build-app.sh --install` replaces the user's installed ClawBar, quitting the running copy; run it only
  when the user asks to install.
