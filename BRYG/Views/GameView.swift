import SwiftUI

struct GameView: View {
    @State private var session: GameSession
    var onNext: (BoardSize) -> Void

    @Environment(ProgressStore.self) private var progress
    @State private var isConfirmingRestart = false
    @State private var isShowingHelp = false
    /// Set by the win sheet; acted on once the sheet has fully dismissed so navigation isn't dropped.
    @State private var pendingNext: BoardSize?

    init(session: GameSession, onNext: @escaping (BoardSize) -> Void) {
        _session = State(initialValue: session)
        self.onNext = onNext
    }

    var body: some View {
        VStack(spacing: 24) {
            stats

            Spacer(minLength: 0)

            BoardView(board: session.board, onSwipe: session.move, onTap: session.slide(from:))
                .padding(8)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.cornerRadius, style: .continuous))

            if session.isSolved && session.win == nil {
                Button("New Board", systemImage: "arrow.counterclockwise", action: session.restart)
                    .primaryActionStyle()
                    .controlSize(.large)
            } else {
                progressBar
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .navigationTitle(session.size.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("How to Play", systemImage: "questionmark") { isShowingHelp = true }
                Button("New Board", systemImage: "arrow.counterclockwise", action: requestRestart)
            }
        }
        .confirmationDialog("Start a new board?", isPresented: $isConfirmingRestart, titleVisibility: .visible) {
            Button("New Board", role: .destructive, action: session.restart)
        } message: {
            Text("Your moves on this board will be lost.")
        }
        .sheet(item: $session.win, onDismiss: openPendingNext) { result in
            WinView(result: result, onPlayAgain: session.restart) { next in
                pendingNext = next
            }
        }
        .sheet(isPresented: $isShowingHelp) {
            HowToPlayView()
        }
        .sensoryFeedback(.selection, trigger: session.moves)
        .sensoryFeedback(trigger: session.isSolved) { _, solved in
            solved ? .success : nil
        }
    }

    private var stats: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(session.moves, format: .number)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(session.moves)))
                    .animation(.snappy, value: session.moves)
                    .accessibilityIdentifier("moves")
                caption("Moves")
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Group {
                    if let best = progress.bestMoves(for: session.size) {
                        Text(best, format: .number)
                    } else {
                        Text(verbatim: "–")
                    }
                }
                .font(.title2.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                caption("Best")
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var progressBar: some View {
        let total = session.size.blockCount
        let correct = session.board.correctCount
        return VStack(spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary)
                    Capsule()
                        .fill(.primary)
                        .frame(width: geometry.size.width * CGFloat(correct) / CGFloat(total))
                }
            }
            .frame(height: 4)
            .animation(.snappy, value: correct)

            Text("\(correct) of \(total) in place")
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private func caption(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .textCase(.uppercase)
            .font(.caption.weight(.semibold))
            .tracking(1.5)
            .foregroundStyle(.secondary)
    }

    private func openPendingNext() {
        guard let next = pendingNext else { return }
        pendingNext = nil
        onNext(next)
    }

    private func requestRestart() {
        if session.moves > 0 && !session.isSolved {
            isConfirmingRestart = true
        } else {
            session.restart()
        }
    }
}

#Preview {
    let progress = ProgressStore.preview
    NavigationStack {
        GameView(session: GameSession(size: .eight, progress: progress), onNext: { _ in })
    }
    .environment(progress)
}
