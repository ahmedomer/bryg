import SwiftUI

struct WinView: View {
    let result: WinResult
    var onPlayAgain: () -> Void
    var onNext: (BoardSize) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Height of the content, measured so the sheet fits it exactly.
    @State private var contentHeight: CGFloat?

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                if !reduceMotion {
                    Confetti()
                }
                BrandMark(size: 72)
            }
            .padding(.top, 32)

            VStack(spacing: 6) {
                Text(result.isNewBest ? "New best!" : "Solved!")
                    .font(.largeTitle.weight(.bold))
                Text("^[\(result.moves) move](inflect: true) on \(result.size.title)")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                if !result.isNewBest {
                    Text("Your best is \(result.best)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .multilineTextAlignment(.center)

            if let unlocked = result.unlocked {
                Label("\(unlocked.title) unlocked", systemImage: "lock.open.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.quaternary, in: .rect(cornerRadius: 4, style: .continuous))
            }

            VStack(spacing: 12) {
                if let next = result.size.next {
                    Button {
                        onNext(next)
                        dismiss()
                    } label: {
                        Text("Play \(next.title)").frame(maxWidth: .infinity)
                    }
                    .primaryActionStyle()
                }
                Button {
                    dismiss()
                    onPlayAgain()
                } label: {
                    Text("Play Again").frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
            }
            .controlSize(.large)
            .padding(.top, 8)
        }
        .padding(24)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height
        } action: {
            contentHeight = $0
        }
        // A fixed detent such as .medium is too short on iPad and cuts off the buttons,
        // so fit the sheet to the measured content instead.
        .presentationDetents(contentHeight.map { [.height($0)] } ?? [.medium])
        .presentationDragIndicator(.visible)
    }
}

/// A short burst of the four block colors.
private struct Confetti: View {
    private struct Piece: Identifiable {
        let id: Int
        let color: BlockColor
        let offset: CGSize
        let rotation: Double
    }

    @State private var pieces: [Piece] = (0..<28).map { id in
        Piece(
            id: id,
            color: BlockColor.allCases[id % 4],
            offset: CGSize(width: .random(in: -170...170), height: .random(in: -120...90)),
            rotation: .random(in: -360...360)
        )
    }
    @State private var isExploded = false

    var body: some View {
        ZStack {
            ForEach(pieces) { piece in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(piece.color.color)
                    .frame(width: 9, height: 9)
                    .rotationEffect(.degrees(isExploded ? piece.rotation : 0))
                    .offset(isExploded ? piece.offset : .zero)
                    .opacity(isExploded ? 0 : 1)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.3)) { isExploded = true }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    Text("Board")
        .sheet(isPresented: .constant(true)) {
            WinView(
                result: WinResult(size: .six, moves: 64, previousBest: 80, unlocked: .eight),
                onPlayAgain: {},
                onNext: { _ in }
            )
        }
}
