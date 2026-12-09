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
            let layout = Layout(side: side, dimension: board.dimension)

            ZStack(alignment: .topLeading) {
                ForEach(BlockColor.allCases, id: \.self) { color in
                    CornerBracket(color: color)
                        .stroke(color.color, style: StrokeStyle(lineWidth: Layout.bracketWidth, lineJoin: .round))
                }

                RoundedRectangle(cornerRadius: Theme.tileRadius(for: layout.cell * 2), style: .continuous)
                    .fill(Theme.surface)
                    .frame(width: layout.gridSide, height: layout.gridSide)
                    .offset(x: Layout.inset, y: Layout.inset)

                ForEach(placedTiles) { placed in
                    TileView(color: placed.tile.color, side: layout.tileSide, showsSymbol: differentiateWithoutColor)
                        .position(
                            x: layout.center(of: board.column(of: placed.index)),
                            y: layout.center(of: board.row(of: placed.index))
                        )
                }
            }
            .frame(width: side, height: side)
            .contentShape(.rect)
            .gesture(input(layout: layout))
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

    /// Geometry of the board: a uniform grid of cells, framed by colored corner brackets.
    /// Sizes are clamped at zero because the board can be offered no space before its first
    /// real layout pass, and SwiftUI rejects negative frame sizes.
    private struct Layout {
        /// Thickness of the colored corner brackets.
        static let bracketWidth: CGFloat = 3
        /// Space between the brackets and the grid.
        static let bracketSpacing: CGFloat = 7
        /// Distance from the board's edge to the grid.
        static let inset = bracketWidth + bracketSpacing

        let dimension: Int
        let gridSide: CGFloat
        let cell: CGFloat
        let tileSide: CGFloat

        init(side: CGFloat, dimension: Int) {
            self.dimension = dimension
            gridSide = max(0, side - Self.inset * 2)
            cell = gridSide / CGFloat(dimension)
            tileSide = max(0, cell - max(1.5, cell * 0.07))
        }

        /// Center of a block in the given row or column, along one axis.
        func center(of line: Int) -> CGFloat {
            Self.inset + (CGFloat(line) + 0.5) * cell
        }

        /// The row or column under a point along one axis, if it is over the grid.
        func line(at position: CGFloat) -> Int? {
            let local = position - Self.inset
            guard cell > 0, local >= 0 else { return nil }
            let index = Int((local / cell).rounded(.down))
            return index < dimension ? index : nil
        }
    }

    private func input(layout: Layout) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onEnded { value in
                let translation = value.translation
                if hypot(translation.width, translation.height) < tapThreshold {
                    let location = value.startLocation
                    guard let row = layout.line(at: location.y), let column = layout.line(at: location.x) else {
                        return
                    }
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

/// An L-shaped stroke in one corner of the board, running halfway along both edges.
/// The four brackets together frame the board and show which corner belongs to which color.
nonisolated private struct CornerBracket: Shape {
    let color: BlockColor

    /// Space left between neighboring brackets at the middle of each edge.
    private let midGap: CGFloat = 12
    private let radius: CGFloat = 4

    func path(in rect: CGRect) -> Path {
        let inset = rect.insetBy(dx: 1.5, dy: 1.5)
        var path = Path()
        path.move(to: CGPoint(x: inset.midX - midGap / 2, y: inset.minY))
        path.addLine(to: CGPoint(x: inset.minX + radius, y: inset.minY))
        path.addArc(
            tangent1End: CGPoint(x: inset.minX, y: inset.minY),
            tangent2End: CGPoint(x: inset.minX, y: inset.minY + radius),
            radius: radius
        )
        path.addLine(to: CGPoint(x: inset.minX, y: inset.midY - midGap / 2))

        // The path above is the top-left corner; mirror it into the other three.
        let flipX = color == .red || color == .green
        let flipY = color == .yellow || color == .green
        let transform = CGAffineTransform(translationX: flipX ? rect.width : 0, y: flipY ? rect.height : 0)
            .scaledBy(x: flipX ? -1 : 1, y: flipY ? -1 : 1)
        return path.applying(transform)
    }
}

#Preview {
    @Previewable @State var board = Board(size: .eight)
    BoardView(board: board, onSwipe: { board.move($0) }, onTap: { board.slide(from: $0) })
        .padding()
}
