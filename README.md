<img src="BRYG/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="88" alt="BRYG app icon">

# BRYG

[![CI](https://github.com/ahmedomer/bryg/actions/workflows/ci.yml/badge.svg)](https://github.com/ahmedomer/bryg/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE.md)

A minimal sliding puzzle for iPhone and iPad. Slide the blocks until every color sits in its own corner, in as few moves as you can.

[Download on the App Store](https://apps.apple.com/app/id1007459535)

<p>
  <img src="docs/images/home.png" width="200" alt="Home screen listing the board sizes">
  <img src="docs/images/game.png" width="200" alt="An 8 by 8 board in progress">
  <img src="docs/images/win.png" width="200" alt="The win sheet after solving a board">
  <img src="docs/images/game-dark.png" width="200" alt="A 4 by 4 board in dark mode">
</p>

## How to play

- **Swipe** up, down, left or right to slide a block into the empty space.
- **Tap** a block in the same row or column as the empty space to slide the whole line. Each block that moves counts as one move.
- The colored corners around the board show where each color belongs: **blue** top-left, **red** top-right, **yellow** bottom-left, **green** bottom-right.

There are five board sizes: 4×4, 6×6, 8×8, 12×12 and 16×16. Solving one unlocks the next, your best score is kept for each, and an unfinished game is saved after every move. Same-colored blocks are interchangeable, so every shuffled board can be solved.

## Features

- No ads, accounts, tracking or network access
- Light and dark mode, iPhone and iPad
- VoiceOver actions, shapes on blocks for Differentiate Without Color, and Reduce Motion support
- No third-party dependencies

## Building

Requires Xcode 26 or later. Open `BRYG.xcodeproj` and run the `BRYG` scheme on a simulator; no setup is needed. To run on a device, see [Running on your own device](CONTRIBUTING.md#running-on-your-own-device).

```sh
xcodebuild test -project BRYG.xcodeproj -scheme BRYG \
  -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO
```

## Project structure

```
BRYG/
  App/          Entry point and public links
  Model/        Game rules (Board, BlockColor, BoardSize, Direction)
  Game/         GameSession and ProgressStore
  Views/        SwiftUI screens
  Design/       Colors, logo and shared styles
  Resources/    Asset catalog and privacy manifest
BRYGTests/      Unit tests (Swift Testing)
BRYGUITests/    UI tests (XCTest)
Config/         Signing settings
appstore/       App Store listing copy and submission guide
docs/           Website: privacy policy and support (GitHub Pages)
```

The game rules have no UI dependencies and are covered by unit tests. Progress is stored on the device as versioned JSON (`progress.v1`) in `UserDefaults`.

## Contributing

Bug reports and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Privacy

BRYG collects no data. See the [privacy policy](docs/privacy.md).

## License

[MIT](LICENSE.md)
