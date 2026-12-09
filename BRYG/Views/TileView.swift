import SwiftUI

struct TileView: View {
    let color: BlockColor
    let side: CGFloat
    var showsSymbol = false

    var body: some View {
        RoundedRectangle(cornerRadius: Theme.tileRadius(for: side), style: .continuous)
            .fill(color.color)
            .overlay {
                if showsSymbol {
                    Image(systemName: color.symbol)
                        .font(.system(size: side * 0.36, weight: .bold))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .frame(width: side, height: side)
    }
}

#Preview {
    HStack {
        ForEach(BlockColor.allCases, id: \.self) { color in
            TileView(color: color, side: 56, showsSymbol: true)
        }
    }
}
