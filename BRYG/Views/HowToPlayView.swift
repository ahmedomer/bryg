import SwiftUI

struct HowToPlayView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(spacing: 16) {
                    BrandMark(size: 64)
                    Text("How to Play")
                        .font(.largeTitle.weight(.bold))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 24)

                step(
                    symbol: "hand.draw",
                    title: "Swipe to slide",
                    text: "Swipe up, down, left or right to slide a block into the empty space."
                )
                step(
                    symbol: "hand.tap",
                    title: "Tap to push a line",
                    text: """
                        Tap a block in line with the empty space to slide the whole row or column. \
                        Each block that moves counts as a move.
                        """
                )
                step(
                    symbol: "square.grid.2x2",
                    title: "Sort the colors",
                    text: """
                        The colored corners around the board show where each color belongs: blue top-left, \
                        red top-right, yellow bottom-left, green bottom-right. Fewest moves wins.
                        """
                )
            }
            .padding(28)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                dismiss()
            } label: {
                Text("Let's Play").frame(maxWidth: .infinity)
            }
            .primaryActionStyle()
            .controlSize(.large)
            .padding(.horizontal, 28)
            .padding(.bottom, 12)
        }
        .presentationDragIndicator(.visible)
    }

    private func step(symbol: String, title: LocalizedStringKey, text: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(text)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HowToPlayView()
}
