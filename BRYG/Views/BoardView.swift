import SwiftUI

/// Draws the board and turns touches into moves: a swipe slides one block, a tap pushes a line.
struct BoardView: View {
    let board: Board
    var onSwipe: (Direction) -> Void = { _ in }
    var onTap: (Int) -> Void = { _ in }

    @Environment(\.accessibilityDifferentiateWithoutColor) private var differentiateWithoutColor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    /// Movement below this distance (in points) counts as a tap rather than a swipe.
    private let tapThreshold: CGFloat = 12

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let layout = Layout(side: side, dimension: board.dimension)
            let tileSide = max(0, layout.cell - max(1, layout.cell * 0.08))

            ZStack(alignment: .topLeading) {
                trays(side: side)

                ForEach(placedTiles) { placed in
                    TileView(color: placed.tile.color, side: tileSide, showsSymbol: differentiateWithoutColor)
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

    /// Geometry of the board: four trays separated by a gap, each holding half the rows and
    /// columns of blocks with an even colored margin on every side.
    private struct Layout {
        /// Gap between the four trays.
        static let trayGap: CGFloat = 3
        /// Colored margin between a tray's edge and its blocks.
        static let trayPadding: CGFloat = 7

        let half: CGFloat
        let cell: CGFloat
        let perTray: Int

        /// Sizes are clamped at zero: before the first real layout pass the board can be
        /// offered no space, and SwiftUI rejects negative frame sizes.
        init(side: CGFloat, dimension: Int) {
            half = max(0, (side - Self.trayGap) / 2)
            perTray = dimension / 2
            cell = max(0, (half - Self.trayPadding * 2) / CGFloat(perTray))
        }

        /// Origin of the tray holding the given row or column.
        func trayOrigin(of line: Int) -> CGFloat {
            line < perTray ? 0 : half + Self.trayGap
        }

        /// Center of a block in the given row or column, along one axis.
        func center(of line: Int) -> CGFloat {
            trayOrigin(of: line) + Self.trayPadding + (CGFloat(line % perTray) + 0.5) * cell
        }

        /// The row or column under a point along one axis, if it is over a block.
        func line(at position: CGFloat) -> Int? {
            let isSecondHalf = position >= half + Self.trayGap / 2
            let local = position - (isSecondHalf ? half + Self.trayGap : 0) - Self.trayPadding
            guard cell > 0, local >= 0 else { return nil }
            let index = Int((local / cell).rounded(.down))
            guard index < perTray else { return nil }
            return index + (isSecondHalf ? perTray : 0)
        }
    }

    /// Four colored trays, one per quadrant, so each color's corner is obvious at a glance.
    private func trays(side: CGFloat) -> some View {
        let half = max(0, (side - Layout.trayGap) / 2)
        let offset = half + Layout.trayGap
        return ZStack(alignment: .topLeading) {
            ForEach(BlockColor.allCases, id: \.self) { color in
                let row = color == .yellow || color == .green ? 1 : 0
                let column = color == .red || color == .green ? 1 : 0
                RoundedRectangle(cornerRadius: Theme.cornerRadius, style: .continuous)
                    .fill(color.color.opacity(colorScheme == .dark ? 0.32 : 0.26))
                    .frame(width: half, height: half)
                    .offset(x: CGFloat(column) * offset, y: CGFloat(row) * offset)
            }
        }
    }

    private func input(layout: Layout) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onEnded { value in
                let translation = value.translation
                if hypot(translation.width, translation.height) < tapThreshold {
                    let location = value.startLocation
                    guard let row = layout.line(at: location.y), let column = layout.line(at: location.x) else { return }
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
