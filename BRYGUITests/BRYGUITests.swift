import XCTest

/// Drives the real app through its main flows. Set `TEST_RUNNER_SCREENSHOTS=/some/dir`
/// when running `xcodebuild test` to also save each screen as a PNG.
@MainActor
final class BRYGUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testFirstLaunchTutorialHomeAndPlay() {
        let app = launch(progressJSON: nil)

        XCTAssertTrue(app.staticTexts["How to Play"].waitForExistence(timeout: 5))
        snapshot("01-tutorial")
        app.buttons["Let's Play"].tap()

        let firstSize = app.buttons["size-4"]
        XCTAssertTrue(firstSize.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["size-6"].isEnabled, "6 × 6 starts locked")
        snapshot("02-home")

        app.buttons["About"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["Privacy Policy"].firstMatch.waitForExistence(timeout: 5))
        snapshot("02b-about")
        app.buttons["Done"].tap()

        firstSize.tap()
        let board = app.otherElements["board"]
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        snapshot("03-game")

        // The empty slot starts bottom-right, so down and right are always legal first moves.
        board.swipeDown()
        board.swipeRight()
        XCTAssertNotEqual(app.staticTexts["moves"].firstMatch.label, "0")
        snapshot("04-game-moved")
    }

    func testSolvingShowsWinAndUnlocksNextSize() {
        // One green block sits in the yellow quadrant next to the empty slot: one swipe right solves it.
        let colors: [Int?] = [0, 0, 1, 1, 0, 0, 1, 1, 2, 3, nil, 3, 2, 2, 3, 3]
        let cells = colors.enumerated()
            .map { index, color in color.map { #"{"id":\#(index),"color":\#($0)}"# } ?? "null" }
            .joined(separator: ",")
        let progress =
            #"{"bestMoves":{},"unlocked":[4],"hasSeenTutorial":true,"savedGames":{"4":{"moves":0,"board":{"size":4,"emptyIndex":10,"cells":[\#(cells)]}}}}"#
        let app = launch(progressJSON: progress)

        let firstSize = app.buttons["size-4"]
        XCTAssertTrue(firstSize.waitForExistence(timeout: 5))
        firstSize.tap()

        let board = app.otherElements["board"]
        XCTAssertTrue(board.waitForExistence(timeout: 5))
        board.swipeRight()

        XCTAssertTrue(app.staticTexts["New best!"].waitForExistence(timeout: 5))
        XCTAssertTrue(
            app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "6 × 6 unlocked")).firstMatch.exists)
        sleep(2)  // let the confetti settle
        snapshot("05-win")

        app.buttons["Play 6 × 6"].tap()
        XCTAssertTrue(app.navigationBars["6 × 6"].waitForExistence(timeout: 5))
        snapshot("06-next-size")
    }

    /// Progress with a few sizes unlocked; run with the simulator in dark mode to capture dark screens.
    func testUnlockedSizes() {
        let app = launch(
            progressJSON: #"{"bestMoves":{"4":31},"unlocked":[4,6,8],"hasSeenTutorial":true,"savedGames":{}}"#)
        XCTAssertTrue(app.buttons["size-8"].waitForExistence(timeout: 5))
        snapshot("07-home-unlocked")
        app.buttons["size-16"].tap()  // locked: stays on home
        app.buttons["size-8"].tap()
        XCTAssertTrue(app.otherElements["board"].waitForExistence(timeout: 5))
        snapshot("08-game-8x8")
    }

    // MARK: - Helpers

    /// Launches with the given progress injected through the arguments domain, so tests never
    /// depend on what an earlier run saved. `nil` means a first launch.
    private func launch(progressJSON: String?) -> XCUIApplication {
        let app = XCUIApplication()
        let hex = (progressJSON.map { Data($0.utf8) } ?? Data()).map { String(format: "%02x", $0) }.joined()
        app.launchArguments = ["-progress.v1", progressJSON == nil ? "none" : "<\(hex)>"]
        app.launch()
        return app
    }

    private func snapshot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        if let directory = ProcessInfo.processInfo.environment["SCREENSHOTS"] {
            let url = URL(fileURLWithPath: directory).appendingPathComponent("\(name).png")
            try? screenshot.pngRepresentation.write(to: url)
        }
    }
}
