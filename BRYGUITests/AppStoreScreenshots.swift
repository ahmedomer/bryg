import XCTest

/// Captures the app screens used in the App Store screenshots. Run `scripts/app-store-screenshots.sh`,
/// which sets up the simulators and lays out the final images. Skipped unless a folder is given in
/// `SCREENSHOTS` (pass `TEST_RUNNER_SCREENSHOTS` to `xcodebuild`), so normal test runs skip it.
///
/// Each test injects a prepared game state, opens one screen and saves it as `<iphone|ipad>-<name>.png`.
@MainActor
final class AppStoreScreenshots: XCTestCase {
    private var directory: URL!

    override func setUpWithError() throws {
        let path = ProcessInfo.processInfo.environment["SCREENSHOTS"]
        try XCTSkipIf(path == nil, "Set TEST_RUNNER_SCREENSHOTS to capture App Store screens.")
        directory = URL(fileURLWithPath: path!)
        continueAfterFailure = false
    }

    /// An 8 × 8 board partway through.
    func test1Play() {
        let board = Self.board(dimension: 8, swaps: 14, seed: 8)
        let app = launch(
            progress: progress(unlocked: [4, 6, 8], best: [4: 31, 6: 88, 8: 214], saved: [8: (board, 142)]))
        open(app, size: 8)
        capture("1-play")
    }

    /// The home screen with a few sizes solved and one in progress.
    func test2Boards() {
        let board = Self.board(dimension: 12, swaps: 40, seed: 12)
        let app = launch(
            progress: progress(
                unlocked: [4, 6, 8, 12], best: [4: 31, 6: 88, 8: 214], saved: [12: (board, 57)]))
        XCTAssertTrue(app.buttons["size-12"].waitForExistence(timeout: 5))
        capture("2-boards")
    }

    /// A 6 × 6 board with only a few blocks left to place.
    func test3Close() {
        let board = Self.board(dimension: 6, swaps: 4, seed: 6)
        let app = launch(progress: progress(unlocked: [4, 6, 8], best: [4: 31, 6: 88], saved: [6: (board, 71)]))
        open(app, size: 6)
        capture("3-close")
    }

    /// The win sheet, caught while the confetti is in the air.
    func test4Win() {
        let app = launch(
            progress: progress(
                unlocked: [4, 6], best: [4: 31, 6: 88], saved: [6: (Self.oneMoveFromSolved(dimension: 6), 63)]))
        let board = open(app, size: 6)
        board.swipeRight()
        // The confetti fades within about a second, so capture at a fixed moment rather than
        // after polling for the sheet, then check the sheet is the one we expected.
        Thread.sleep(forTimeInterval: 0.5)
        capture("4-win")
        XCTAssertTrue(app.staticTexts["New best!"].exists)
    }

    /// A 16 × 16 board. The script runs this one with the simulator in dark mode.
    func test5Dark() {
        let board = Self.board(dimension: 16, swaps: 60, seed: 16)
        let app = launch(
            progress: progress(
                unlocked: [4, 6, 8, 12, 16], best: [4: 31, 6: 88, 8: 214, 12: 597, 16: 1_164],
                saved: [16: (board, 803)]))
        open(app, size: 16)
        capture("5-dark")
    }

    // MARK: - Helpers

    private typealias Cells = [Int?]

    @discardableResult
    private func open(_ app: XCUIApplication, size: Int) -> XCUIElement {
        let row = app.buttons["size-\(size)"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        let board = app.otherElements["board"]
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        Thread.sleep(forTimeInterval: 0.6)  // let the navigation transition finish
        return board
    }

    private func launch(progress: String) -> XCUIApplication {
        let app = XCUIApplication()
        let hex = Data(progress.utf8).map { String(format: "%02x", $0) }.joined()
        app.launchArguments = ["-progress.v1", "<\(hex)>"]
        app.launch()
        return app
    }

    private func capture(_ name: String) {
        let idiom = UIDevice.current.userInterfaceIdiom == .pad ? "ipad" : "iphone"
        let url = directory.appendingPathComponent("\(idiom)-\(name).png")
        XCTAssertNoThrow(try XCUIScreen.main.screenshot().pngRepresentation.write(to: url))
    }

    /// Saved progress in the app's JSON format.
    private func progress(unlocked: [Int], best: [Int: Int], saved: [Int: (cells: Cells, moves: Int)]) -> String {
        let bests = best.map { #""\#($0.key)":\#($0.value)"# }.joined(separator: ",")
        let games = saved.map { size, game in
            let cells = game.cells.enumerated()
                .map { index, color in color.map { #"{"id":\#(index),"color":\#($0)}"# } ?? "null" }
                .joined(separator: ",")
            let empty = game.cells.firstIndex(of: nil)!
            return
                #""\#(size)":{"moves":\#(game.moves),"board":{"size":\#(size),"emptyIndex":\#(empty),"cells":[\#(cells)]}}"#
        }
        .joined(separator: ",")
        let sizes = unlocked.map(String.init).joined(separator: ",")
        return #"{"bestMoves":{\#(bests)},"unlocked":[\#(sizes)],"hasSeenTutorial":true,"savedGames":{\#(games)}}"#
    }

    /// Color index of the quadrant a cell belongs to: 0 blue, 1 red, 2 yellow, 3 green.
    private static func home(_ index: Int, _ dimension: Int) -> Int {
        let half = dimension / 2
        return (index / dimension < half ? 0 : 2) + (index % dimension < half ? 0 : 1)
    }

    /// A solved layout with the empty cell at `empty`.
    private static func solved(dimension: Int, empty: Int) -> Cells {
        (0..<dimension * dimension).map { $0 == empty ? nil : home($0, dimension) }
    }

    /// A solved board with some blocks swapped across quadrants, so it looks partway through.
    private static func board(dimension: Int, swaps: Int, seed: UInt64) -> Cells {
        var random = SplitMix64(seed: seed)
        let count = dimension * dimension
        var cells = solved(dimension: dimension, empty: Int(random.next() % UInt64(count)))
        var done = 0
        while done < swaps {
            let a = Int(random.next() % UInt64(count))
            let b = Int(random.next() % UInt64(count))
            guard let first = cells[a], let second = cells[b], first != second else { continue }
            cells.swapAt(a, b)
            done += 1
        }
        return cells
    }

    /// A board that one swipe right solves: a green block sits just inside the yellow quadrant.
    private static func oneMoveFromSolved(dimension: Int) -> Cells {
        let half = dimension / 2
        let empty = (dimension - 2) * dimension + half - 1  // yellow quadrant, next to green
        var cells = solved(dimension: dimension, empty: empty)
        cells.swapAt(empty, empty + 1)
        return cells
    }
}

/// Deterministic random numbers, so every run captures the same boards.
private struct SplitMix64 {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
