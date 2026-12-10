import SwiftUI

struct RootView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var path: [GameSession] = []
    @State private var isShowingTutorial = false

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(onSelect: open)
                .navigationDestination(for: GameSession.self) { session in
                    GameView(session: session, onNext: open)
                        // A new identity per session, so replacing the path resets the game screen's
                        // own state (dialogs, pending navigation) instead of reusing the previous one's.
                        .id(ObjectIdentifier(session))
                }
        }
        .tint(.primary)
        .sheet(isPresented: $isShowingTutorial, onDismiss: progress.markTutorialSeen) {
            HowToPlayView()
        }
        .onAppear {
            isShowingTutorial = !progress.hasSeenTutorial
        }
    }

    /// Opens a board size, resuming its saved game if there is one. The session is created here,
    /// in response to a tap, because SwiftUI can build a destination's views several times.
    private func open(_ size: BoardSize) {
        path = [GameSession(size: size, progress: progress)]
    }
}

#Preview {
    RootView()
        .environment(ProgressStore.preview)
}
