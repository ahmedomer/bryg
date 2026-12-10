import Foundation

/// Public web pages the app links to. They're served by GitHub Pages from the repo's `docs/` folder.
nonisolated enum AppLinks {
    static let privacyPolicy = URL(string: "https://ahmedomer.github.io/bryg/privacy.html")!
    static let support = URL(string: "https://ahmedomer.github.io/bryg/support.html")!
}
