/// The board sizes a player progresses through. Every size is even so the board splits into four equal quadrants.
nonisolated enum BoardSize: Int, CaseIterable, Identifiable, Sendable {
    case four = 4
    case six = 6
    case eight = 8
    case twelve = 12
    case sixteen = 16

    var id: Int { rawValue }

    /// Number of cells along one edge.
    var dimension: Int { rawValue }

    /// Number of blocks on the board (every cell except the empty one).
    var blockCount: Int { dimension * dimension - 1 }

    var title: String { "\(dimension) × \(dimension)" }

    var name: String {
        switch self {
        case .four: "Warm-up"
        case .six: "Easy"
        case .eight: "Medium"
        case .twelve: "Hard"
        case .sixteen: "Classic"
        }
    }

    /// The size that must be solved to unlock this one, if any.
    var previous: BoardSize? {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self), index > 0 else { return nil }
        return all[index - 1]
    }

    /// The size unlocked by solving this one, if any.
    var next: BoardSize? {
        let all = Self.allCases
        guard let index = all.firstIndex(of: self), index + 1 < all.count else { return nil }
        return all[index + 1]
    }
}

nonisolated extension BoardSize: Codable, CodingKeyRepresentable, Comparable {
    static func < (lhs: BoardSize, rhs: BoardSize) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
