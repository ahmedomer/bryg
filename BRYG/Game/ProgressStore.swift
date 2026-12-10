import Foundation
import Observation

/// A game in progress, saved so closing the app never loses it.
nonisolated struct SavedGame: Codable, Hashable, Sendable {
    var board: Board
    var moves: Int
}

/// The outcome of solving a board.
nonisolated struct WinResult: Hashable, Identifiable, Sendable {
    let size: BoardSize
    let moves: Int
    /// Best score before this win, if the player had solved this size before.
    let previousBest: Int?
    /// The size this win unlocked for the first time, if any.
    let unlocked: BoardSize?

    var id: Self { self }

    var isNewBest: Bool {
        previousBest.map { moves < $0 } ?? true
    }

    var best: Int {
        min(moves, previousBest ?? moves)
    }
}

/// Everything the app remembers between launches.
nonisolated struct Progress: Codable, Equatable, Sendable {
    var bestMoves: [BoardSize: Int] = [:]
    var unlocked: Set<BoardSize> = [BoardSize.allCases[0]]
    var savedGames: [BoardSize: SavedGame] = [:]
    var hasSeenTutorial = false
}

/// Owns the player's progress and persists it to `UserDefaults` as JSON.
@Observable
final class ProgressStore {
    static let storageKey = "progress.v1"

    private(set) var progress: Progress

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.storageKey),
            let stored = try? JSONDecoder().decode(Progress.self, from: data)
        {
            progress = stored
        } else {
            progress = Progress()
        }
    }

    // MARK: - Queries

    func isUnlocked(_ size: BoardSize) -> Bool {
        progress.unlocked.contains(size)
    }

    func bestMoves(for size: BoardSize) -> Int? {
        progress.bestMoves[size]
    }

    func savedGame(for size: BoardSize) -> SavedGame? {
        progress.savedGames[size]
    }

    var hasSeenTutorial: Bool {
        progress.hasSeenTutorial
    }

    // MARK: - Updates

    func save(_ game: SavedGame, for size: BoardSize) {
        progress.savedGames[size] = game
        persist()
    }

    func discardGame(for size: BoardSize) {
        guard progress.savedGames.removeValue(forKey: size) != nil else { return }
        persist()
    }

    /// Records a solved board: updates the best score, unlocks the next size and clears the saved game.
    func recordWin(size: BoardSize, moves: Int) -> WinResult {
        let previousBest = progress.bestMoves[size]
        progress.bestMoves[size] = min(moves, previousBest ?? moves)
        progress.savedGames[size] = nil

        var newlyUnlocked: BoardSize?
        if let next = size.next, !progress.unlocked.contains(next) {
            progress.unlocked.insert(next)
            newlyUnlocked = next
        }
        persist()
        return WinResult(size: size, moves: moves, previousBest: previousBest, unlocked: newlyUnlocked)
    }

    func markTutorialSeen() {
        guard !progress.hasSeenTutorial else { return }
        progress.hasSeenTutorial = true
        persist()
    }

    // MARK: - Persistence

    private func persist() {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}

extension ProgressStore {
    /// An in-memory store for SwiftUI previews.
    static var preview: ProgressStore {
        let defaults = UserDefaults(suiteName: "preview")!
        defaults.removePersistentDomain(forName: "preview")
        let store = ProgressStore(defaults: defaults)
        store.markTutorialSeen()
        _ = store.recordWin(size: .four, moves: 38)
        return store
    }
}
