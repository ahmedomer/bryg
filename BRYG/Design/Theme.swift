import SwiftUI

enum Theme {
    static let background = Color.appBackground
    static let surface = Color.boardSurface
    /// Corner radius for cards and containers: crisp rather than bubbly.
    static let cornerRadius: CGFloat = 10

    /// Corner radius for a square block of the given side.
    static func tileRadius(for side: CGFloat) -> CGFloat {
        min(side * 0.12, 6)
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

/// "BRYG" set in SF Pro Black, expanded width. Color is left to the brand mark.
struct Wordmark: View {
    var size: CGFloat = 40

    var body: some View {
        Text(verbatim: "BRYG")
            .font(.system(size: size, weight: .black))
            .fontWidth(.expanded)
            .tracking(size * 0.06)
            .foregroundStyle(.primary)
            .accessibilityLabel("BRYG")
    }
}

#Preview {
    VStack(spacing: 24) {
        BrandMark(size: 96)
        Wordmark()
    }
}
