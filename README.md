<img src="BRYG/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="88" alt="BRYG app icon">

# BRYG

[![CI](https://github.com/ahmedomer/bryg/actions/workflows/ci.yml/badge.svg)](https://github.com/ahmedomer/bryg/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE.md)

A minimal sliding puzzle for iPhone and iPad. Slide the blocks until every color sits in its own corner, in as few moves as you can.

**[Download on the App Store](https://apps.apple.com/app/id1007459535)**

<p>
  <img src="docs/images/home.png" width="200" alt="Home screen listing the board sizes">
  <img src="docs/images/game.png" width="200" alt="An 8 by 8 board in progress">
  <img src="docs/images/win.png" width="200" alt="The win sheet after solving a board">
  <img src="docs/images/game-dark.png" width="200" alt="A 4 by 4 board in dark mode">
</p>

## Contents

- [How to play](#how-to-play)
- [Features](#features)
- [Requirements](#requirements)
- [Getting started](#getting-started)
- [Running on a device](#running-on-a-device)
- [Testing](#testing)
- [Project structure](#project-structure)
- [Architecture](#architecture)
- [Things that are not obvious](#things-that-are-not-obvious)
- [Releasing](#releasing)
- [Contributing](#contributing) · [Privacy](#privacy) · [License](#license)

## How to play

- **Swipe** up, down, left or right to slide a block into the empty space. The block moves in the direction you swipe.
- **Tap** a block in the same row or column as the empty space to slide the whole line. Each block that moves counts as one move, so tapping is never cheaper than swiping.
- The colored corners around the board show where each color belongs: **blue** top-left, **red** top-right, **yellow** bottom-left, **green** bottom-right.

There are five board sizes: 4×4, 6×6, 8×8, 12×12 and 16×16. Solving one unlocks the next, your best score is kept for each, and an unfinished game is saved after every move.

## Features

- No ads, accounts, analytics, tracking or network access
- Light and dark mode, iPhone (portrait) and iPad (all orientations)
- VoiceOver actions, shapes on blocks for Differentiate Without Color, and Reduce Motion support
- Haptic feedback on moves and wins
- No third-party dependencies: Apple frameworks only

## Requirements

| | Version |
|---|---|
| Xcode | 26 or later |
| iOS / iPadOS deployment target | 26.0 |
| Swift | 6 language mode, complete strict concurrency |

There is nothing to install: no CocoaPods, no Swift packages, no code generation.

## Getting started

```sh
git clone https://github.com/ahmedomer/bryg.git
cd bryg
open BRYG.xcodeproj
```

Pick any iPhone or iPad simulator and run the **BRYG** scheme (⌘R). Simulator builds need no signing setup.

## Running on a device

A device build needs your own Apple developer team, and a bundle identifier your team can register. The committed defaults live in [`Config/Signing.xcconfig`](Config/Signing.xcconfig), which leaves the team empty and then includes an optional, git-ignored `Config/Signing.local.xcconfig`. Create that file:

```
DEVELOPMENT_TEAM = ABCDE12345
BRYG_BUNDLE_IDENTIFIER = com.example.bryg
```

- Your team ID is on [developer.apple.com/account](https://developer.apple.com/account) under **Membership details**. A free personal team works for running on your own device.
- `com.ahmedomer.bryg` is registered to the App Store app, so anyone else must use a different identifier. The test targets derive theirs from it (`.tests`, `.uitests`).
- Don't set the team in Xcode's **Signing & Capabilities** tab. Xcode writes the change into `project.pbxproj`, which would commit your team ID; the local file keeps it out of git.
- On the device, turn on **Settings → Privacy & Security → Developer Mode** the first time.

If Xcode says your signing certificate is "not trusted", the Apple WWDR G3 intermediate certificate is missing from your keychain. Download it from [Apple PKI](https://www.apple.com/certificateauthority/) and open it.

## Testing

Run every test in Xcode with **⌘U**, or from the command line:

```sh
xcodebuild test \
  -project BRYG.xcodeproj \
  -scheme BRYG \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -parallel-testing-enabled NO \
  CODE_SIGNING_ALLOWED=NO
```

Use any simulator you have; `xcrun simctl list devices available` lists them. `-parallel-testing-enabled NO` stops Xcode from cloning simulators for the UI tests, which is slow and can fail. `CODE_SIGNING_ALLOWED=NO` lets you skip setting up signing.

| Target | Framework | Covers |
|---|---|---|
| `BRYGTests` | Swift Testing | Board generation, moves, line slides, solving, seeded generation, progress persistence and unlocking |
| `BRYGUITests` | XCTest | First launch and tutorial, About screen, playing a board, solving a board and unlocking the next size, locked sizes. `AppStoreScreenshots` captures the App Store screens and only runs when a screenshot folder is set (see [Releasing](#releasing)). |

To save screenshots of each screen the UI tests visit, set a folder:

```sh
mkdir -p /tmp/bryg-shots
TEST_RUNNER_SCREENSHOTS=/tmp/bryg-shots xcodebuild test ... -only-testing:BRYGUITests
```

`xcodebuild` passes environment variables that start with `TEST_RUNNER_` to the test runner with the prefix removed, so the tests read `SCREENSHOTS`. Setting it also runs the `AppStoreScreenshots` captures. For dark-mode screenshots, run `xcrun simctl ui booted appearance dark` and then restart the simulator: some simulator versions only apply the change at boot.

### Formatting

Code is formatted with `swift format`, which ships with Xcode. The settings are in [`.swift-format`](.swift-format): 4-space indents and a 120-character line limit.

```sh
swift format format --in-place --recursive BRYG BRYGTests BRYGUITests scripts   # fix
swift format lint --strict --recursive BRYG BRYGTests BRYGUITests scripts        # check, as CI does
```

### Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every pull request and every push to `main`, in two jobs:

- **lint:** runs the formatting check above.
- **test:** picks an iPhone simulator, waits for it to finish booting, then runs all tests without signing. A failed test is retried once, because freshly booted simulators sometimes refuse the first app launch.

## Project structure

```
BRYG/
├── App/
│   ├── BRYGApp.swift          App entry point; creates the ProgressStore and injects it into the environment
│   └── AppLinks.swift         Privacy policy and support URLs (served from docs/)
├── Model/                     The game rules. Pure Swift, no SwiftUI, fully unit-tested
│   ├── Board.swift            Grid of tiles plus one empty cell: shuffling, moves, line slides, solved check
│   ├── BlockColor.swift       The four colors and the quadrant each belongs to
│   ├── BoardSize.swift        4×4 to 16×16: names, unlock order (previous/next)
│   ├── Direction.swift        Up/down/left/right and their row and column steps
│   └── SeededGenerator.swift  SplitMix64 random generator for repeatable boards in tests
├── Game/
│   ├── GameSession.swift      One play-through: board, move count, win; saves after every move
│   └── ProgressStore.swift    Best scores, unlocked sizes, saved games and tutorial flag in UserDefaults
├── Views/
│   ├── RootView.swift         NavigationStack, first-launch tutorial, navigation to the next size
│   ├── HomeView.swift         Logo, headline and the list of board sizes
│   ├── GameView.swift         Move counter, board, progress bar, restart and the win sheet
│   ├── BoardView.swift        Draws the grid and colored corner brackets; turns taps and swipes into moves
│   ├── TileView.swift         One block, with a shape overlay for Differentiate Without Color
│   ├── WinView.swift          Win sheet: confetti, score, best and the next size
│   ├── HowToPlayView.swift    Three-step tutorial
│   └── AboutView.swift        Version number, privacy policy and support links
├── Design/
│   └── Theme.swift            Colors, corner radii, button style, logo views and the board-size glyph
└── Resources/
    ├── Assets.xcassets        App icon, accent color, block and background colors (light and dark)
    └── PrivacyInfo.xcprivacy  Privacy manifest: no tracking, no data collected, UserDefaults reason CA92.1
BRYGTests/                     Unit tests: BoardTests, ProgressTests
BRYGUITests/                   UI tests that drive the app on a simulator, plus the App Store screen captures
BRYG.xcodeproj/                Project, plus the shared BRYG scheme in xcshareddata/
Config/
└── Signing.xcconfig           Team and bundle identifier; includes the git-ignored Signing.local.xcconfig
scripts/
├── generate-app-icon.swift    Draws AppIcon.png from code
├── app-store-screenshots.sh   Captures the app on the simulators and builds the App Store screenshots
└── app-store-screenshots.swift  Lays out each screenshot: headline, brand color and device frame
docs/                          GitHub Pages site: home, privacy policy, support, README screenshots
appstore/
├── metadata.md                App Store name, subtitle, keywords, description and review notes
├── privacy-guide.md           How to publish the privacy policy and fill in App Store Connect
└── screenshots/               Generated App Store screenshots (git-ignored)
.github/                       CI workflow, Dependabot, bug report form and pull request template
.swift-format, .editorconfig   Code style
```

## Architecture

The app has three layers, and each depends only on the one below it.

1. **Model** (`BRYG/Model`): value types that hold the rules. `Board` stores the cells row-major as `[Tile?]`, where `nil` is the empty cell. Each `Tile` has a stable `id`, so SwiftUI can animate a block as it moves. All model types are `Codable`, `Hashable` and `Sendable`.
2. **State** (`BRYG/Game`): two `@Observable` classes. `ProgressStore` is created once in `BRYGApp` and shared through `.environment`. `RootView` creates a `GameSession` for each size the player opens, and resumes the saved game if there is one.
3. **Views** (`BRYG/Views`): SwiftUI only. They read state and call methods on it; they never change a `Board` directly.

**A move, step by step:**

1. `BoardView` gets a drag. A drag shorter than 12 points is a tap and slides a line; a longer one is a swipe in its main direction.
2. It calls `GameSession.move(_:)` or `slide(from:)`, which updates the board and the move count.
3. If the board is now solved, the session calls `ProgressStore.recordWin`, which updates the best score, unlocks the next size, deletes the saved game and returns a `WinResult`. `GameView` shows that result as a sheet.
4. If not, the session saves the board and move count with `ProgressStore.save`.

**Persistence:** all progress is one `Progress` value, encoded as JSON and stored in `UserDefaults` under the key `progress.v1`. It is written after every change. Nothing leaves the device.

## Things that are not obvious

**Every board is solvable.** A shuffled 15-puzzle is unsolvable half the time, because of parity. BRYG doesn't have that problem: blocks of the same color are interchangeable, so any arrangement can be sorted. `Board(size:)` shuffles one quadrant's worth of each color, drops the last block to make the empty cell (always bottom-right at the start), and reshuffles if the result happens to be solved already. Because the dropped block is random, one color has one block fewer than the others. `isSolved` only checks the blocks that exist.

**Swipe direction is the direction the block moves.** Swiping up moves the block *below* the empty cell up into it. `Board.sourceIndex(for:)` finds that block.

**New files need no project changes.** The project uses Xcode's folder-synchronized groups (`objectVersion = 77`), so any file you add under `BRYG/`, `BRYGTests/` or `BRYGUITests/` is part of its target automatically. You rarely need to edit `project.pbxproj`, and when you do, Xcode may reorder it the next time it opens the project. Commit that reordering on its own.

**Code runs on the main actor by default.** The app target sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, so every type is `@MainActor` unless marked otherwise. Model types are declared `nonisolated` so they can be used anywhere, including tests and `Codable`. Custom `Shape`s must be `nonisolated` too, as `CornerBracket` in `BoardView.swift` is, because `Shape`'s requirements aren't main-actor isolated.

**The shared scheme must stay in git.** CI and fresh clones need `BRYG.xcodeproj/xcshareddata/xcschemes/BRYG.xcscheme`. Many global git ignore files ignore `*.xcscheme`, so `.gitignore` explicitly un-ignores this one. If you change test settings in the scheme editor, check that the scheme file shows up in `git status`.

**UI tests start from a known state.** They never depend on what an earlier run saved. Each launch passes the progress as a launch argument, `-progress.v1 <hex-encoded JSON>`. Launch arguments in this form are read into the `UserDefaults` argument domain and take precedence over saved values, so `ProgressStore` loads them as if they were stored. `none` means a first launch. Element identifiers the tests use: `size-4` to `size-16` for the size rows, `board` and `moves`.

**UI tests run one at a time.** The scheme turns off parallel testing for `BRYGUITests`. Pass `-parallel-testing-enabled NO` on the command line as well.

**Changing what's saved needs a plan.** `Progress` is decoded from saved JSON at launch. If decoding fails, the player starts over with nothing unlocked. Adding a property with a default value is safe only if you also write a custom decoder that falls back to the default when the key is missing. For anything bigger, use a new key such as `progress.v2` and migrate from `progress.v1`. Add a test to `ProgressTests` either way.

**Release builds treat warnings as errors.** A Debug build that shows a warning will fail to archive. Debug-only helpers such as `ProgressStore.preview` are compiled in every configuration so that previews never break a Release build.

**Board geometry is clamped.** During layout SwiftUI can briefly offer a zero-sized frame. `BoardView.Layout` clamps every size at zero, which avoids "Invalid frame dimension" warnings. Keep that in place if you change the layout.

**The app icon is generated.** `AppIcon.png` comes from [`scripts/generate-app-icon.swift`](scripts/generate-app-icon.swift). If you change the block colors in the asset catalog, update the script to match, then run it:

```sh
swift scripts/generate-app-icon.swift BRYG/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
```

**The website is in this repository.** `docs/` is a GitHub Pages site (Settings → Pages → deploy from `main`, folder `/docs`). The in-app links in `AppLinks.swift` point to it, and so does the App Store listing, so keep the URLs working.

## Releasing

Maintainers only. Releases go out from `main`.

1. Update `MARKETING_VERSION` (for example `2.1`) and increment `CURRENT_PROJECT_VERSION`. Both are in the BRYG target's build settings. App Store Connect rejects an upload whose build number it has seen before.
2. Update "What's New" and any other changed copy in [`appstore/metadata.md`](appstore/metadata.md).
3. If the app looks different, regenerate the screenshots with `scripts/app-store-screenshots.sh` (about four minutes) and upload them from `appstore/screenshots/`. Headlines and colors are in `scripts/app-store-screenshots.swift`.
4. In Xcode, choose **Product → Archive** with a real team set in `Config/Signing.local.xcconfig`, then **Validate** and **Distribute** from the Organizer.
5. Tag the release: `git tag v2.1 && git push --tags`.

The privacy label stays "Data Not Collected" as long as the app makes no network requests and stores nothing outside the device. [`appstore/privacy-guide.md`](appstore/privacy-guide.md) covers the App Store Connect forms.

## Contributing

This is a personal project. Bug reports are welcome, but I'm not accepting pull requests right now. [CONTRIBUTING.md](CONTRIBUTING.md) covers the project principles, setup, tests, code style, and branch and commit naming.

## Privacy

BRYG collects no data. See the [privacy policy](docs/privacy.md).

## License

[MIT](LICENSE.md)
