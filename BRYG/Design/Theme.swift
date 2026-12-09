import SwiftUI

enum Theme {
    static let background = Color.appBackground
    static let surface = Color.boardSurface
    /// Corner radius for cards and containers: just enough to soften the edge.
    static let cornerRadius: CGFloat = 6

    /// Corner radius for a square block of the given side: very subtle, never above 3pt.
    static func tileRadius(for side: CGFloat) -> CGFloat {
        min(side * 0.06, 3)
    }
}

extension View {
    /// The app's main call to action. The app tints with `.primary`, which flips between
    /// near-black and near-white, so the label uses the background color to always contrast.
    func primaryActionStyle() -> some View {
        buttonStyle(.glassProminent)
            .foregroundStyle(Theme.background)
    }
}

extension BlockColor {
    var color: Color {
        switch self {
        case .blue: .blockBlue
        case .red: .blockRed
        case .yellow: .blockYellow
        case .green: .blockGreen
        }
    }

    var name: String {
        switch self {
        case .blue: "Blue"
        case .red: "Red"
        case .yellow: "Yellow"
        case .green: "Green"
        }
    }

    /// Shape shown on tiles when the system "Differentiate Without Color" setting is on.
    var symbol: String {
        switch self {
        case .blue: "circle.fill"
        case .red: "triangle.fill"
        case .yellow: "square.fill"
        case .green: "diamond.fill"
        }
    }
}

/// The four colored squares that stand for BRYG, laid out in their home quadrants.
struct BrandMark: View {
    var size: CGFloat = 64

    var body: some View {
        let gap = size * 0.08
        let tile = (size - gap) / 2
        Grid(horizontalSpacing: gap, verticalSpacing: gap) {
            GridRow {
                square(.blue, tile)
                square(.red, tile)
            }
            GridRow {
                square(.yellow, tile)
                square(.green, tile)
            }
        }
        .accessibilityHidden(true)
    }

    private func square(_ color: BlockColor, _ side: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: Theme.tileRadius(for: side), style: .continuous)
            .fill(color.color)
            .frame(width: side, height: side)
    }
}

/// "BRYG" as a small, widely tracked logotype. Color is left to the brand mark.
struct Wordmark: View {
    var size: CGFloat = 15

    var body: some View {
        Text(verbatim: "BRYG")
            .font(.system(size: size, weight: .semibold))
            .tracking(size * 0.4)
            .foregroundStyle(.primary)
            .accessibilityLabel("BRYG")
    }
}

/// The brand mark and wordmark side by side.
struct Logotype: View {
    var body: some View {
        HStack(spacing: 10) {
            BrandMark(size: 18)
            Wordmark()
        }
        .accessibilityElement(children: .combine)
    }
}

/// A board of the given size drawn solved, used as a thumbnail for each level.
struct BoardGlyph: View {
    let size: BoardSize
    var side: CGFloat = 34

    var body: some View {
        Canvas { context, canvasSize in
            let dimension = size.dimension
            let cell = canvasSize.width / CGFloat(dimension)
            let gap = max(0.5, cell * 0.14)
            for row in 0..<dimension {
                for column in 0..<dimension where !(row == dimension - 1 && column == dimension - 1) {
                    let color = BlockColor.home(row: row, column: column, dimension: dimension)
                    let rect = CGRect(
                        x: CGFloat(column) * cell + gap / 2,
                        y: CGFloat(row) * cell + gap / 2,
                        width: cell - gap,
                        height: cell - gap
                    )
                    context.fill(Path(rect), with: .color(color.color))
                }
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 24) {
        Logotype()
        HStack {
            ForEach(BoardSize.allCases) { BoardGlyph(size: $0) }
        }
    }
}
