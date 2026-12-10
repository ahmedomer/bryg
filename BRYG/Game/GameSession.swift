import Observation

/// One play-through of a board size: the live board, the move count and the win, if any.
@Observable
final class GameSession {
    let size: BoardSize
    private(set) var board: Board
    private(set) var moves: Int
    /// Set when the board is solved; the UI presents it and clears it on dismiss.
    var win: WinResult?

    @ObservationIgnored private let progress: ProgressStore

    var isSolved: Bool { board.isSolved }

    /// Resumes the saved game for `size`, or starts a fresh board.
    init(size: BoardSize, progress: ProgressStore) {
        self.size = size
        self.progress = progress
        if let saved = progress.savedGame(for: size) {
            board = saved.board
            moves = saved.moves
        } else {
            board = Board(size: size)
            moves = 0
        }
    }

    /// Starts from a specific board (previews and tests).
    init(board: Board, progress: ProgressStore) {
        self.size = board.size
        self.board = board
        self.moves = 0
        self.progress = progress
    }

    func move(_ direction: Direction) {
        guard !isSolved, board.move(direction) else { return }
        didMove(count: 1)
    }

    func slide(from index: Int) {
        guard !isSolved else { return }
        let count = board.slide(from: index)
        guard count > 0 else { return }
        didMove(count: count)
    }

    func restart() {
        board = Board(size: size)
        moves = 0
        win = nil
        progress.discardGame(for: size)
    }

    private func didMove(count: Int) {
        moves += count
        if board.isSolved {
            win = progress.recordWin(size: size, moves: moves)
        } else {
            progress.save(SavedGame(board: board, moves: moves), for: size)
        }
    }
}

/// Sessions are navigation values. Two sessions are equal only if they are the same object.
extension GameSession: Hashable {
    nonisolated static func == (lhs: GameSession, rhs: GameSession) -> Bool {
        lhs === rhs
    }

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}
