import SwiftUI

/// Draws the board and turns touches into moves: a swipe slides one block, a tap pushes a line.
struct BoardView: View {
    let board: Board
    var onSwipe: (Direction) -> Void = { _ in }
    var onTap: (Int) -> Void = { _ in }

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Movement below this distance (in points) counts as a tap rather than a swipe.
    private let tapThreshold: CGFloat = 12

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let cell = side / CGFloat(board.dimension)
            let tileSide = cell - max(1, cell * 0.1)

            ZStack(alignment: .topLeading) {
                quadrants(side: side)

                ForEach(placedTiles) { placed in
                    TileView(color: placed.tile.color, side: tileSide, showsSymbol: differentiateWithoutColor)
                        .position(
                            x: (CGFloat(board.column(of: placed.index)) + 0.5) * cell,
                            y: (CGFloat(board.row(of: placed.index)) + 0.5) * cell
                        )
                }
            }
            .frame(width: side, height: side)
            .contentShape(.rect)
            .gesture(input(cell: cell))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(reduceMotion ? nil : .snappy(duration: 0.16), value: board)
        .accessibilityIdentifier("board")
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Board, \(board.size.title)")
        .accessibilityValue("\(board.correctCount) of \(board.size.blockCount) blocks in their corner")
        .accessibilityHint("Use the actions to slide a block into the empty space.")
        .accessibilityAction(named: "Slide up") { onSwipe(.up) }
        .accessibilityAction(named: "Slide down") { onSwipe(.down) }
        .accessibilityAction(named: "Slide left") { onSwipe(.left) }
        .accessibilityAction(named: "Slide right") { onSwipe(.right) }
    }

    /// A faint tint behind each quadrant shows where every color belongs.
    private func quadrants(side: CGFloat) -> some View {
        let half = side / 2
        return ZStack(alignment: .topLeading) {
            ForEach(BlockColor.allCases, id: \.self) { color in
                let row = color == .yellow || color == .green ? 1 : 0
                let column = color == .red || color == .green ? 1 : 0
                RoundedRectangle(cornerRadius: Theme.cornerRadius * 0.6, style: .continuous)
                    .fill(color.color.opacity(0.12))
                    .frame(width: half, height: half)
                    .offset(x: CGFloat(column) * half, y: CGFloat(row) * half)
            }
        }
    }

    private func input(cell: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onEnded { value in
                let translation = value.translation
                if hypot(translation.width, translation.height) < tapThreshold {
                    let row = Int(value.startLocation.y / cell)
                    let column = Int(value.startLocation.x / cell)
                    guard (0..<board.dimension).contains(row), (0..<board.dimension).contains(column) else { return }
                    onTap(board.index(row: row, column: column))
                } else if abs(translation.width) > abs(translation.height) {
                    onSwipe(translation.width > 0 ? .right : .left)
                } else {
                    onSwipe(translation.height > 0 ? .down : .up)
                }
            }
    }

    private struct PlacedTile: Identifiable {
        let index: Int
        let tile: Board.Tile
        var id: Int { tile.id }
    }

    private var placedTiles: [PlacedTile] {
        board.cells.enumerated().compactMap { index, tile in
            tile.map { PlacedTile(index: index, tile: $0) }
        }
    }
}

#Preview {
    @Previewable @State var board = Board(size: .eight)
    BoardView(board: board, onSwipe: { board.move($0) }, onTap: { board.slide(from: $0) })
        .padding()
}
