import SwiftUI

struct RootView: View {
    @Environment(ProgressStore.self) private var progress
    @State private var path: [BoardSize] = []
    @State private var isShowingTutorial = false

    var body: some View {
        NavigationStack(path: $path) {
            HomeView()
                .navigationDestination(for: BoardSize.self) { size in
                    GameView(session: GameSession(size: size, progress: progress)) { next in
                        path = [next]
                    }
                    // A new identity per size, so replacing the path swaps in a fresh session
                    // instead of reusing the previous view's state.
                    .id(size)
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
}

#Preview {
    RootView()
        .environment(ProgressStore.preview)
}
