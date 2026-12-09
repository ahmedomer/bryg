import Foundation
import Testing

@testable import BRYG

@MainActor
struct ProgressTests {
    private let defaults: UserDefaults

    init() {
        let suite = "BRYGTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
    }

    /// A 4×4 board one swipe (right) away from solved: a green block sits in the yellow quadrant.
    private func nearlySolvedBoard() -> Board {
        Board(
            size: .four,
            colors: [
                .blue, .blue, .red, .red,
                .blue, .blue, .red, .red,
                .yellow, .green, nil, .green,
                .yellow, .yellow, .green, .green,
            ])
    }

    @Test func freshProgressUnlocksOnlyTheFirstSize() {
        let store = ProgressStore(defaults: defaults)
        #expect(store.isUnlocked(.four))
        #expect(!store.isUnlocked(.six))
        #expect(store.bestMoves(for: .four) == nil)
        #expect(!store.hasSeenTutorial)
    }

    @Test func winRecordsBestAndUnlocksNextSizeOnce() {
        let store = ProgressStore(defaults: defaults)

        let first = store.recordWin(size: .four, moves: 40)
        #expect(first.isNewBest)
        #expect(first.unlocked == .six)
        #expect(store.isUnlocked(.six))

        let worse = store.recordWin(size: .four, moves: 55)
        #expect(!worse.isNewBest)
        #expect(worse.best == 40)
        #expect(worse.unlocked == nil)
        #expect(store.bestMoves(for: .four) == 40)

        let better = store.recordWin(size: .four, moves: 31)
        #expect(better.isNewBest)
        #expect(store.bestMoves(for: .four) == 31)
    }

    @Test func lastSizeUnlocksNothing() {
        let store = ProgressStore(defaults: defaults)
        #expect(store.recordWin(size: .sixteen, moves: 900).unlocked == nil)
    }

    @Test func progressSurvivesRelaunch() {
        let store = ProgressStore(defaults: defaults)
        let game = SavedGame(board: Board(size: .six), moves: 12)
        store.save(game, for: .six)
        _ = store.recordWin(size: .four, moves: 25)
        store.markTutorialSeen()

        let relaunched = ProgressStore(defaults: defaults)
        #expect(relaunched.progress == store.progress)
        #expect(relaunched.savedGame(for: .six) == game)
        #expect(relaunched.bestMoves(for: .four) == 25)
        #expect(relaunched.hasSeenTutorial)
    }

    @Test func corruptDataFallsBackToFreshProgress() {
        defaults.set(Data("not json".utf8), forKey: ProgressStore.storageKey)
        #expect(ProgressStore(defaults: defaults).progress == Progress())
    }

    @Test func sessionSavesAfterEachMoveAndResumes() {
        let store = ProgressStore(defaults: defaults)
        let session = GameSession(size: .eight, progress: store)
        let direction = Direction.allCases.first { session.board.canMove($0) }!
        session.move(direction)

        #expect(session.moves == 1)
        #expect(store.savedGame(for: .eight) == SavedGame(board: session.board, moves: 1))

        let resumed = GameSession(size: .eight, progress: store)
        #expect(resumed.board == session.board)
        #expect(resumed.moves == 1)
    }

    @Test func solvingRecordsWinAndClearsSavedGame() {
        let store = ProgressStore(defaults: defaults)
        let session = GameSession(board: nearlySolvedBoard(), progress: store)
        store.save(SavedGame(board: session.board, moves: 0), for: .four)

        session.move(.right)

        #expect(session.isSolved)
        #expect(session.win?.moves == 1)
        #expect(session.win?.unlocked == .six)
        #expect(store.bestMoves(for: .four) == 1)
        #expect(store.savedGame(for: .four) == nil)
    }

    @Test func solvedBoardIgnoresFurtherInput() {
        let store = ProgressStore(defaults: defaults)
        let session = GameSession(board: nearlySolvedBoard(), progress: store)
        session.move(.right)
        let solved = session.board

        session.move(.left)
        session.slide(from: 0)

        #expect(session.board == solved)
        #expect(session.moves == 1)
    }

    @Test func restartClearsSavedGameAndMoves() {
        let store = ProgressStore(defaults: defaults)
        let session = GameSession(size: .four, progress: store)
        let direction = Direction.allCases.first { session.board.canMove($0) }!
        session.move(direction)

        session.restart()

        #expect(session.moves == 0)
        #expect(store.savedGame(for: .four) == nil)
    }
}
