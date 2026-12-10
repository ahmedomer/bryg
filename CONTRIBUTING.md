# Contributing to BRYG

This is a personal project. Bug reports are welcome through [GitHub Issues](https://github.com/ahmedomer/bryg/issues), but I'm not accepting pull requests right now. The rest of this guide documents how the project is built, tested and changed.

## Principles

BRYG is deliberately small. Changes should keep it:

- **Offline and private:** no network requests, accounts, analytics, ads or tracking. The App Store privacy label is "Data Not Collected", and it should stay that way.
- **Dependency-free:** Apple frameworks only.
- **Minimal:** a calm interface with few moving parts.

## Getting started

You need Xcode 26 or later.

```sh
git clone https://github.com/ahmedomer/bryg.git
cd bryg
open BRYG.xcodeproj
```

Simulator builds and tests need no setup.

### Running on your own device

Signing is configured in `Config/Signing.xcconfig`. To run on a device, create `Config/Signing.local.xcconfig`, which git ignores, with your team ID and a bundle identifier your team can register:

```
DEVELOPMENT_TEAM = ABCDE12345
BRYG_BUNDLE_IDENTIFIER = com.example.bryg
```

Don't set the team in Xcode's Signing & Capabilities tab: that writes it into `project.pbxproj`. Your team ID is shown at [developer.apple.com/account](https://developer.apple.com/account) under Membership details.

## Project layout

The [README](README.md#project-structure) describes every folder and file, and how the layers fit together. Read [Things that are not obvious](README.md#things-that-are-not-obvious) before your first change.

## Tests

Run everything from Xcode with **⌘U**, or from the command line:

```sh
xcodebuild test -project BRYG.xcodeproj -scheme BRYG \
  -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO
```

Use any iPhone simulator you have installed. Changes to the game rules should come with unit tests in `BRYGTests`.

## Code style

Formatting is checked with `swift format`, which comes with Xcode. The configuration is in `.swift-format`.

```sh
swift format format --in-place --recursive BRYG BRYGTests BRYGUITests scripts   # fix
swift format lint --strict --recursive BRYG BRYGTests BRYGUITests scripts        # check
```

## Commits and pull requests

- Branch from `main` and name branches by change type, for example `feat/undo` or `fix/win-sheet`.
- Commit titles follow [Conventional Commits](https://www.conventionalcommits.org): `feat:`, `fix:`, `docs:`, `test:`, `build:`, `ci:`, `style:`, `perf:`, `chore:` or `refactor:`.
- Keep pull requests focused, and include screenshots for UI changes.
- CI checks formatting and runs the tests on every pull request.

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE.md).
