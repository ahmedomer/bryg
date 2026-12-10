import Foundation
import Testing

@testable import BRYG

struct BoardTests {
    /// A solved 4×4 layout with the empty slot in the bottom-right corner.
    private static let solved4: [BlockColor?] = [
        .blue, .blue, .red, .red,
        .blue, .blue, .red, .red,
        .yellow, .yellow, .green, .green,
        .yellow, .yellow, .green, nil,
    ]

    @Test(arguments: BoardSize.allCases)
    func shuffledBoardHasCorrectColorCounts(size: BoardSize) {
        var generator = SeededGenerator(seed: 42)
        let board = Board(size: size, using: &generator)
        let quarter = size.dimension * size.dimension / 4

        #expect(board.cells.count == size.dimension * size.dimension)
        #expect(board.cells.filter { $0 == nil }.count == 1)
        #expect(board.cells[board.emptyIndex] == nil)

        let counts = BlockColor.allCases.map { color in board.cells.filter { $0?.color == color }.count }
        #expect(counts.filter { $0 == quarter }.count == 3)
        #expect(counts.filter { $0 == quarter - 1 }.count == 1)
    }

    @Test(arguments: BoardSize.allCases)
    func shuffledBoardIsNeverSolved(size: BoardSize) {
        var generator = SeededGenerator(seed: 7)
        for _ in 0..<50 {
            #expect(!Board(size: size, using: &generator).isSolved)
        }
    }

    @Test func sameSeedProducesSameBoard() {
        var first = SeededGenerator(seed: 2015)
        var second = SeededGenerator(seed: 2015)
        #expect(Board(size: .eight, using: &first) == Board(size: .eight, using: &second))
    }

    @Test func tileIdentitiesAreUnique() {
        let board = Board(size: .sixteen)
        let ids = board.cells.compactMap { $0?.id }
        #expect(Set(ids).count == ids.count)
    }

    @Test func solvedLayoutIsSolved() {
        let board = Board(size: .four, colors: Self.solved4)
        #expect(board.isSolved)
        #expect(board.correctCount == 15)
    }

    @Test func swappedBlocksAreNotSolved() {
        var colors = Self.solved4
        colors.swapAt(0, 3)  // blue <-> red
        let board = Board(size: .four, colors: colors)
        #expect(!board.isSolved)
        #expect(board.correctCount == 13)
    }

    @Test func solvedWithEmptySlotInAnyQuadrant() {
        // Empty slot in the blue quadrant: one fewer blue, a full set of greens.
        let colors: [BlockColor?] = [
            nil, .blue, .red, .red,
            .blue, .blue, .red, .red,
            .yellow, .yellow, .green, .green,
            .yellow, .yellow, .green, .green,
        ]
        #expect(Board(size: .four, colors: colors).isSolved)
    }

    @Test func movesAtEdgeDoNothing() {
        var board = Board(size: .four, colors: Self.solved4)  // empty at bottom-right
        let before = board
        let movedUp = board.move(.up)
        #expect(!movedUp)  // nothing below the empty slot
        let movedLeft = board.move(.left)
        #expect(!movedLeft)  // nothing to its right
        #expect(board == before)
        #expect(board.canMove(.down))
        #expect(board.canMove(.right))
    }

    @Test func swipeSlidesNeighborIntoEmptySlot() {
        var board = Board(size: .four, colors: Self.solved4)
        let above = board.cells[11]
        let moved = board.move(.down)
        #expect(moved)
        #expect(board.emptyIndex == 11)
        #expect(board.cells[15] == above)
    }

    @Test(arguments: Direction.allCases)
    func moveThenOppositeRestoresBoard(direction: Direction) {
        var colors = Self.solved4
        colors.swapAt(5, 15)  // put the empty slot in the middle so every direction is legal
        var board = Board(size: .four, colors: colors)
        let before = board
        let moved = board.move(direction)
        #expect(moved)
        let movedBack = board.move(direction.opposite)
        #expect(movedBack)
        #expect(board == before)
    }

    @Test func slideAlongRowMovesEveryBlockBetween() {
        var board = Board(size: .four, colors: Self.solved4)
        let row = Array(board.cells[12..<15])
        let slid = board.slide(from: 12)
        #expect(slid == 3)
        #expect(board.emptyIndex == 12)
        #expect(Array(board.cells[13..<16]) == row)
    }

    @Test func slideAlongColumnMovesEveryBlockBetween() {
        var board = Board(size: .four, colors: Self.solved4)
        let slid = board.slide(from: 3)
        #expect(slid == 3)
        #expect(board.emptyIndex == 3)
    }

    @Test func slideOffLineOrOnEmptyDoesNothing() {
        var board = Board(size: .four, colors: Self.solved4)
        let before = board
        let slidOffLine = board.slide(from: 0)
        #expect(slidOffLine == 0)
        let slidOnEmpty = board.slide(from: 15)
        #expect(slidOnEmpty == 0)
        let slidOutOfBounds = board.slide(from: 99)
        #expect(slidOutOfBounds == 0)
        #expect(board == before)
    }

    @Test func boardRoundTripsThroughCoding() throws {
        let board = Board(size: .six)
        let data = try JSONEncoder().encode(board)
        #expect(try JSONDecoder().decode(Board.self, from: data) == board)
    }
}
