/// The puzzle state: a square grid of colored blocks with exactly one empty cell.
///
/// Cells are stored row-major. Blocks of the same color are interchangeable, so every
/// shuffled board is solvable (the parity constraint of the classic 15-puzzle does not apply).
nonisolated struct Board: Codable, Hashable, Sendable {
    /// A block with a stable identity so the UI can animate it as it moves.
    struct Tile: Codable, Hashable, Identifiable, Sendable {
        let id: Int
        let color: BlockColor
    }

    let size: BoardSize
    private(set) var cells: [Tile?]
    private(set) var emptyIndex: Int

    var dimension: Int { size.dimension }

    // MARK: - Creating boards

    /// A shuffled board. Each color fills one quadrant's worth of cells, then the
    /// bottom-right cell is cleared to make the empty slot. Never returns a solved board.
    init(size: BoardSize, using generator: inout some RandomNumberGenerator) {
        let quarter = size.dimension * size.dimension / 4
        var colors = BlockColor.allCases.flatMap { Array(repeating: $0, count: quarter) }
        var board: Board
        repeat {
            colors.shuffle(using: &generator)
            board = Board(size: size, colors: colors.dropLast().map { $0 } + [nil])
        } while board.isSolved
        self = board
    }

    /// A shuffled board using the system random number generator.
    init(size: BoardSize) {
        var generator = SystemRandomNumberGenerator()
        self.init(size: size, using: &generator)
    }

    /// A board with an explicit layout, row-major. Exactly one entry must be `nil`.
    init(size: BoardSize, colors: [BlockColor?]) {
        precondition(colors.count == size.dimension * size.dimension, "Layout must fill the board")
        let empties = colors.indices.filter { colors[$0] == nil }
        precondition(empties.count == 1, "Board needs exactly one empty cell")
        self.size = size
        self.emptyIndex = empties[0]
        self.cells = colors.enumerated().map { index, color in
            color.map { Tile(id: index, color: $0) }
        }
    }

    // MARK: - Geometry

    func row(of index: Int) -> Int { index / dimension }
    func column(of index: Int) -> Int { index % dimension }
    func index(row: Int, column: Int) -> Int { row * dimension + column }

    func homeColor(at index: Int) -> BlockColor {
        BlockColor.home(row: row(of: index), column: column(of: index), dimension: dimension)
    }

    // MARK: - Moves

    /// The cell holding the block that would slide into the empty slot in `direction`, if any.
    func sourceIndex(for direction: Direction) -> Int? {
        let sourceRow = row(of: emptyIndex) - direction.rowStep
        let sourceColumn = column(of: emptyIndex) - direction.columnStep
        guard (0..<dimension).contains(sourceRow), (0..<dimension).contains(sourceColumn) else { return nil }
        return index(row: sourceRow, column: sourceColumn)
    }

    func canMove(_ direction: Direction) -> Bool {
        sourceIndex(for: direction) != nil
    }

    /// Slides one block into the empty slot. Returns `false` (and changes nothing) at an edge.
    @discardableResult
    mutating func move(_ direction: Direction) -> Bool {
        guard let source = sourceIndex(for: direction) else { return false }
        cells.swapAt(source, emptyIndex)
        emptyIndex = source
        return true
    }

    /// Slides every block between `index` and the empty slot one step toward it, as if the
    /// player pushed the block at `index`. Returns the number of blocks moved (0 if `index`
    /// is not in the empty slot's row or column).
    @discardableResult
    mutating func slide(from index: Int) -> Int {
        guard cells.indices.contains(index), index != emptyIndex else { return 0 }
        let direction: Direction
        let distance: Int
        if row(of: index) == row(of: emptyIndex) {
            let delta = column(of: emptyIndex) - column(of: index)
            direction = delta > 0 ? .right : .left
            distance = abs(delta)
        } else if column(of: index) == column(of: emptyIndex) {
            let delta = row(of: emptyIndex) - row(of: index)
            direction = delta > 0 ? .down : .up
            distance = abs(delta)
        } else {
            return 0
        }
        for _ in 0..<distance {
            move(direction)
        }
        return distance
    }

    // MARK: - Progress

    /// Number of blocks sitting in their color's quadrant.
    var correctCount: Int {
        cells.indices.reduce(0) { count, index in
            guard let tile = cells[index] else { return count }
            return tile.color == homeColor(at: index) ? count + 1 : count
        }
    }

    var isSolved: Bool {
        correctCount == size.blockCount
    }
}
