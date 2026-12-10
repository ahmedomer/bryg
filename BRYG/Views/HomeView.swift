import SwiftUI

struct HomeView: View {
    var onSelect: (BoardSize) -> Void

    @State private var isShowingHelp = false
    @State private var isShowingAbout = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 44) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sort the colors.")
                        .font(.system(size: 40, weight: .regular))
                        .tracking(-0.8)
                    Text("Slide every block into its corner, in as few moves as you can.")
                        .font(.body)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(spacing: 0) {
                    Divider()
                    ForEach(BoardSize.allCases) { size in
                        SizeRow(size: size) { onSelect(size) }
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 28)
            .padding(.bottom, 40)
            .frame(maxWidth: 560, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Logotype()
                    .fixedSize()
                    .padding(.leading, 8)
            }
            .sharedBackgroundVisibility(.hidden)

            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("How to Play", systemImage: "questionmark") { isShowingHelp = true }
                Button("About", systemImage: "info") { isShowingAbout = true }
            }
        }
        .sheet(isPresented: $isShowingHelp) {
            HowToPlayView()
        }
        .sheet(isPresented: $isShowingAbout) {
            AboutView()
        }
    }
}

private struct SizeRow: View {
    let size: BoardSize
    var action: () -> Void
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        let isUnlocked = progress.isUnlocked(size)
        Button(action: action) {
            HStack(spacing: 18) {
                BoardGlyph(size: size)
                    .saturation(isUnlocked ? 1 : 0)
                    .opacity(isUnlocked ? 1 : 0.35)

                VStack(alignment: .leading, spacing: 3) {
                    Text(size.title)
                        .font(.title3.weight(.medium))
                        .monospacedDigit()
                    Text(subtitle(isUnlocked: isUnlocked))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .foregroundStyle(isUnlocked ? .primary : .tertiary)

                Spacer(minLength: 12)

                trailing(isUnlocked: isUnlocked)
            }
            .padding(.vertical, 18)
            .contentShape(.rect)
        }
        .accessibilityIdentifier("size-\(size.dimension)")
        .buttonStyle(.plain)
        .disabled(!isUnlocked)
    }

    private func subtitle(isUnlocked: Bool) -> LocalizedStringKey {
        if !isUnlocked, let previous = size.previous {
            return "Solve \(previous.title) to unlock"
        }
        if let saved = progress.savedGame(for: size) {
            return "In progress · ^[\(saved.moves) move](inflect: true)"
        }
        return LocalizedStringKey(size.name)
    }

    @ViewBuilder
    private func trailing(isUnlocked: Bool) -> some View {
        if !isUnlocked {
            Image(systemName: "lock")
                .font(.footnote)
                .foregroundStyle(.tertiary)
        } else if let best = progress.bestMoves(for: size) {
            VStack(alignment: .trailing, spacing: 1) {
                Text(best, format: .number)
                    .font(.title3.weight(.medium))
                    .monospacedDigit()
                Text("Best")
                    .textCase(.uppercase)
                    .font(.caption2.weight(.semibold))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
            }
        } else {
            Image(systemName: "arrow.right")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.tertiary)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView(onSelect: { _ in })
    }
    .environment(ProgressStore.preview)
}
