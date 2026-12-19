import SwiftUI

struct PlayerBadgeView: View {
    let role: PlayerRole
    let name: String
    let isActive: Bool
    var subtitle: String? = nil
    var compact: Bool = false

    private var initial: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? role.initialFallback : String(trimmed.prefix(1))
    }

    var body: some View {
        HStack(spacing: compact ? 8 : 10) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [role.tint, role.secondaryTint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(initial)
                    .font(Theme.rounded(compact ? 14 : 16, .heavy))
                    .foregroundColor(.white)
            }
            .frame(width: compact ? 34 : 40, height: compact ? 34 : 40)
            .overlay(Circle().stroke(Color.white.opacity(0.55), lineWidth: 1))
            .shadow(color: role.tint.opacity(isActive ? 0.62 : 0.0), radius: 10, x: 0, y: 3)

            VStack(alignment: .leading, spacing: 1) {
                Text(name)
                    .font(Theme.rounded(compact ? 14 : 16, .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
                Text(subtitle ?? role.label)
                    .font(Theme.rounded(10.5, .semibold))
                    .foregroundColor(isActive ? role.tint : Color.white.opacity(0.5))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, compact ? 10 : 12)
        .padding(.vertical, compact ? 8 : 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: compact ? 20 : 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: compact ? 20 : 22, style: .continuous)
                    .fill(role.tint.opacity(isActive ? 0.18 : 0.06))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: compact ? 20 : 22, style: .continuous)
                .stroke(
                    isActive ? role.tint.opacity(0.78) : Color.white.opacity(0.16),
                    lineWidth: isActive ? 1.4 : 1.0
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: compact ? 20 : 22, style: .continuous))
        .shadow(color: role.tint.opacity(isActive ? 0.22 : 0.0), radius: 14, x: 0, y: 6)
    }
}