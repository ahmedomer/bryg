<img src="BRYG/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="96" alt="BRYG app icon">

# BRYG

[Download on the App Store](https://apps.apple.com/app/id1007459535)

BRYG (Blue, Red, Yellow, Green) is a minimal sliding-block puzzle. A square board is filled with colored blocks and one empty space. Slide the blocks until every color sits in its own corner, in as few moves as you can.

## How to play

- **Swipe** up, down, left or right to slide a block into the empty space.
- **Tap** a block in the same row or column as the empty space to slide the whole line. Each block that moves counts as one move.
- Gather **blue** top-left, **red** top-right, **yellow** bottom-left and **green** bottom-right.

Boards come in five sizes: 4×4, 6×6, 8×8, 12×12 and 16×16. Solving one size unlocks the next. Your best score is kept for each size, and an unfinished game is saved automatically.

Same-colored blocks are interchangeable, so every shuffled board can be solved.

## Requirements

- Xcode 26 or later
- iOS 26 or later (iPhone and iPad)
- No third-party dependencies

## Building

Open `BRYG.xcodeproj`, choose your development team under *Signing & Capabilities*, and run the `BRYG` scheme.

From the command line:

```sh
xcodebuild -project BRYG.xcodeproj -scheme BRYG \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro' test
```

To save a screenshot of every screen the UI tests visit, add `TEST_RUNNER_SCREENSHOTS=/path/to/dir` before the command.

## Project structure

```
BRYG/
  App/         App entry point
  Model/       Pure game logic: Board, BlockColor, BoardSize, Direction, SeededGenerator
  Game/        GameSession (one play-through) and ProgressStore (persistence)
  Views/       SwiftUI screens: Root, Home, Game, Board, Tile, Win, How to Play
  Design/      Theme, colors and brand mark
  Resources/   Asset catalog and privacy manifest
BRYGTests/     Unit tests (Swift Testing)
BRYGUITests/   UI tests (XCTest)
appstore/      App Store listing copy and privacy/submission guide
docs/          Public privacy policy and support pages (GitHub Pages)
```

The model has no UI dependencies and is fully covered by unit tests. Progress is stored as versioned JSON (`progress.v1`) in `UserDefaults`. The app collects no data, shows no ads and makes no network requests.

## License

See [LICENSE.md](LICENSE.md).
