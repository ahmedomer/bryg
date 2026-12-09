import SwiftUI

@main
struct BRYGApp: App {
    @State private var progress = ProgressStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(progress)
                .fontDesign(.rounded)
        }
    }
}
