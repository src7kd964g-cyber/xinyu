import SwiftUI

struct BoardCellView: View {
    let tile: Int
    let currentPlayer: Int
    let maleOnTile: Bool
    let femaleOnTile: Bool
    let maleName: String
    let femaleName: String
    let isActiveTurn: Bool

    private var kind: TaskKind {
        BoardTaskProvider.shared.kind(forTile: tile)
    }

    private var isStart: Bool {
        tile == 0
    }

    private var isFinish: Bool {
        tile == BoardLayout.tileCount - 1
    }

    private var band: Double {
        Double(tile / 8) / 7.0
    }

    private var accent: Color {
        if isFinish { return Palette.gold }
        if isStart { return Palette.mint }
        return kind.tint
    }

    private var activeTint: Color? {
        guard isActiveTurn else { return nil }
        if maleOnTile && currentPlayer == 0 { return Palette.blue }
        if femaleOnTile && currentPlayer == 1 { return Palette.pink }
        return nil
    }

    private var borderColor: Color {
        activeTint ?? Color.white.opacity(0.15)
    }

    private var borderWidth: CGFloat {
        activeTint == nil ? 0.8 : 1.8
    }

    private var cornerIcon: String {
        if isFinish { return "crown.fill" }
        if isStart { return "play.fill" }
        return kind.icon
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            accent.opacity(0.20 + 0.12 * band),
                            Palette.violet.opacity(0.13 + 0.08 * band)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.15), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )

            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(borderColor, lineWidth: borderWidth)

            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Text("\(tile + 1)")
                        .font(Theme.rounded(tile + 1 >= 10 ? 8.2 : 9.0, .bold))
                        .foregroundColor(.white.opacity(isStart || isFinish ? 0.96 : 0.72))

                    Spacer(minLength: 1)

                    Image(systemName: cornerIcon)
                        .font(.system(size: isFinish ? 9.5 : 8.0, weight: .bold))
                        .foregroundColor(accent.opacity(0.95))
                }
                .padding(.horizontal, 4)
                .padding(.top, 3)

                Spacer(minLength: 0)

                tokenRow
                    .frame(height: 18)
                    .padding(.bottom, 2)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(accent.opacity(isFinish ? 0.55 : 0.0), lineWidth: isFinish ? 1.2 : 0)
                .allowsHitTesting(false)
        )
        .shadow(color: (activeTint ?? Color.clear).opacity(0.75), radius: activeTint == nil ? 0 : 7, x: 0, y: 0)
        .scaleEffect(activeTint == nil ? 1.0 : 1.025)
        .animation(.spring(response: 0.28, dampingFraction: 0.78), value: currentPlayer)
        .animation(.spring(response: 0.28, dampingFraction: 0.78), value: maleOnTile)
        .animation(.spring(response: 0.28, dampingFraction: 0.78), value: femaleOnTile)
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    @ViewBuilder
    private var tokenRow: some View {
        if maleOnTile || femaleOnTile {
            HStack(spacing: 1) {
                if maleOnTile {
                    BoardTokenView(
                        name: maleName,
                        fallback: "他",
                        tint: Palette.blue,
                        isActive: isActiveTurn && currentPlayer == 0
                    )
                }
                if femaleOnTile {
                    BoardTokenView(
                        name: femaleName,
                        fallback: "她",
                        tint: Palette.pink,
                        isActive: isActiveTurn && currentPlayer == 1
                    )
                }
            }
        } else {
            Color.clear.frame(width: 1, height: 17)
        }
    }
}

private struct BoardTokenView: View {
    let name: String
    let fallback: String
    let tint: Color
    let isActive: Bool

    private var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : String(trimmed.prefix(1))
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [tint, tint.opacity(0.72)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initial)
                .font(Theme.rounded(8.2, .heavy))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(width: 17, height: 17)
        .overlay(
            Circle()
                .stroke(Color.white.opacity(isActive ? 1.0 : 0.72), lineWidth: isActive ? 1.4 : 1.0)
        )
        .shadow(color: tint.opacity(isActive ? 0.8 : 0.35), radius: isActive ? 4 : 2, x: 0, y: 1)
    }
}