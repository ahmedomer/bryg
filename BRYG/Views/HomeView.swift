import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var isShowingHelp = false
    @State private var isShowingAbout = false

    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                VStack(spacing: 16) {
                    BrandMark(size: 72)
                    Wordmark()
                    Text("Sort the colors. Fewest moves wins.")
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 24)

                VStack(spacing: 12) {
                    ForEach(BoardSize.allCases) { size in
                        SizeRow(size: size)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.background)
        .toolbar {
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
    @Environment(ProgressStore.self) private var progress

    var body: some View {
        let isUnlocked = progress.isUnlocked(size)
        NavigationLink(value: size) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(size.title)
                        .font(.title3.weight(.bold))
                        .monospacedDigit()
                    Text(subtitle(isUnlocked: isUnlocked))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                trailing(isUnlocked: isUnlocked)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))
            .contentShape(.rect)
        }
        .accessibilityIdentifier("size-\(size.dimension)")
        .buttonStyle(.plain)
        .disabled(!isUnlocked)
        .opacity(isUnlocked ? 1 : 0.5)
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
            Image(systemName: "lock.fill")
                .foregroundStyle(.secondary)
        } else if let best = progress.bestMoves(for: size) {
            VStack(alignment: .trailing, spacing: 0) {
                Text(best, format: .number)
                    .font(.headline)
                    .monospacedDigit()
                Text("BEST")
                    .font(.caption2.weight(.semibold))
                    .tracking(1)
                    .foregroundStyle(.secondary)
            }
        } else {
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .environment(ProgressStore.preview)
}
