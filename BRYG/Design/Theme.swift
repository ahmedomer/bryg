import SwiftUI

enum Theme {
    static let background = Color.appBackground
    static let surface = Color.boardSurface
    static let cornerRadius: CGFloat = 22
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
        RoundedRectangle(cornerRadius: side * 0.26, style: .continuous)
            .fill(color.color)
            .frame(width: side, height: side)
    }
}

/// "BRYG" with each letter in its color.
struct Wordmark: View {
    var size: CGFloat = 44

    var body: some View {
        HStack(spacing: size * 0.04) {
            ForEach(Array(zip("BRYG", BlockColor.allCases)), id: \.1) { letter, color in
                Text(String(letter)).foregroundStyle(color.color)
            }
        }
        .font(.system(size: size, weight: .black, design: .rounded))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("BRYG")
    }
}

#Preview {
    VStack(spacing: 24) {
        BrandMark(size: 96)
        Wordmark()
    }
}
