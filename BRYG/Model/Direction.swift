/// The direction a block slides. Swiping up slides the block below the empty slot up into it.
nonisolated enum Direction: CaseIterable, Hashable, Sendable {
    case up, down, left, right

    var opposite: Direction {
        switch self {
        case .up: .down
        case .down: .up
        case .left: .right
        case .right: .left
        }
    }

    /// Row offset a block travels when it slides in this direction.
    var rowStep: Int {
        switch self {
        case .up: -1
        case .down: 1
        case .left, .right: 0
        }
    }

    /// Column offset a block travels when it slides in this direction.
    var columnStep: Int {
        switch self {
        case .left: -1
        case .right: 1
        case .up, .down: 0
        }
    }
}
