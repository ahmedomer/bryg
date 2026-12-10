/// One of the four block colors. Each color belongs in one quadrant of the board.
nonisolated enum BlockColor: Int, CaseIterable, Codable, Hashable, Sendable {
    case blue, red, yellow, green

    /// The color whose home quadrant contains the given cell.
    ///
    /// Blue is top-left, red top-right, yellow bottom-left and green bottom-right.
    static func home(row: Int, column: Int, dimension: Int) -> BlockColor {
        let half = dimension / 2
        switch (row < half, column < half) {
        case (true, true): return .blue
        case (true, false): return .red
        case (false, true): return .yellow
        case (false, false): return .green
        }
    }
}
