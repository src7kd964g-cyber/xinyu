import SwiftUI

struct DiceView: View {
    let value: Int
    let isRolling: Bool
    let tint: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white, Color(hex: 0xEEE9FF)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.72), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                )
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.9), lineWidth: 1.2)

            DicePipsView(value: value, tint: tint)
        }
        .frame(width: 62, height: 62)
        .shadow(color: tint.opacity(isRolling ? 0.55 : 0.32), radius: isRolling ? 20 : 10, x: 0, y: 8)
        .scaleEffect(isRolling ? 1.08 : 1.0)
        .rotationEffect(.degrees(isRolling ? Double(value) * 22.0 - 66.0 : 0.0))
        .animation(.spring(response: 0.28, dampingFraction: 0.64), value: value)
        .animation(.easeInOut(duration: 0.22), value: isRolling)
    }
}

private struct DicePipsView: View {
    let value: Int
    let tint: Color

    private var activePips: [Int] {
        switch value {
        case 1: return [4]
        case 2: return [0, 8]
        case 3: return [0, 4, 8]
        case 4: return [0, 2, 6, 8]
        case 5: return [0, 2, 4, 6, 8]
        default: return [0, 2, 3, 5, 6, 8]
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { column in
                        Circle()
                            .fill(
                                activePips.contains(row * 3 + column)
                                    ? (value == 1 ? tint : Palette.midnight)
                                    : Color.clear
                            )
                            .frame(width: 10, height: 10)
                    }
                }
            }
        }
    }
}