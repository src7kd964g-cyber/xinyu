import SwiftUI
import Foundation

// MARK: - Aurora background

struct AuroraBackground: View {
    @State private var animate = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                LinearGradient(
                    colors: [Color(hex: 0x070616), Color(hex: 0x0F0A2B), Color(hex: 0x090C26), Color(hex: 0x0B071B)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(Palette.pink.opacity(0.46))
                    .frame(width: w * 0.95, height: w * 0.95)
                    .blur(radius: 85)
                    .position(
                        x: animate ? w * 0.12 : w * 0.38,
                        y: animate ? h * 0.16 : h * 0.26
                    )

                Circle()
                    .fill(Palette.violet.opacity(0.50))
                    .frame(width: w * 1.05, height: w * 1.05)
                    .blur(radius: 95)
                    .position(
                        x: animate ? w * 0.92 : w * 0.72,
                        y: animate ? h * 0.34 : h * 0.48
                    )

                Circle()
                    .fill(Palette.blue.opacity(0.34))
                    .frame(width: w * 0.9, height: w * 0.9)
                    .blur(radius: 90)
                    .position(
                        x: animate ? w * 0.22 : w * 0.48,
                        y: animate ? h * 0.90 : h * 0.78
                    )

                Circle()
                    .fill(Palette.rose.opacity(0.26))
                    .frame(width: w * 0.72, height: w * 0.72)
                    .blur(radius: 85)
                    .position(
                        x: animate ? w * 0.86 : w * 0.65,
                        y: animate ? h * 0.92 : h * 0.80
                    )

                StarDustView()
                    .opacity(animate ? 1.0 : 0.72)

                LinearGradient(
                    colors: [Color.black.opacity(0.22), Color.clear, Color.black.opacity(0.28)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .onAppear {
                guard !animate else { return }
                withAnimation(.easeInOut(duration: 9.0).repeatForever(autoreverses: true)) {
                    animate = true
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct StarDustView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 8.0)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate

                for i in 0..<52 {
                    let seed = Double(i)
                    let normalizedX = (seed * 73.13 + 19.0).truncatingRemainder(dividingBy: 100.0) / 100.0
                    let normalizedY = (seed * 37.71 + 11.0).truncatingRemainder(dividingBy: 100.0) / 100.0
                    let x = CGFloat(normalizedX) * size.width
                    let y = CGFloat(normalizedY) * size.height
                    let twinkle = 0.35 + 0.65 * abs(sin(time * (0.4 + Double(i % 5) * 0.13) + seed))
                    let radius = CGFloat(0.65 + Double(i % 3) * 0.55)
                    let rect = CGRect(x: x, y: y, width: radius * 2, height: radius * 2)

                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(Color.white.opacity(0.16 + 0.46 * twinkle))
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Glass card

private struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 28
    var tint: Color = .white
    var glow: Bool = true

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.16),
                                    tint.opacity(0.11),
                                    Color.white.opacity(0.03)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.60),
                                Color.white.opacity(0.12),
                                tint.opacity(0.34)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.24), radius: 24, x: 0, y: 14)
            .shadow(color: glow ? tint.opacity(0.20) : Color.clear, radius: 26, x: 0, y: 8)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 28, tint: Color = .white, glow: Bool = true) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, tint: tint, glow: glow))
    }
}

// MARK: - Buttons

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct PrimaryGlassButtonStyle: ButtonStyle {
    var tint: Color = Palette.pink
    var height: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.rounded(17, .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [tint, tint.opacity(0.68)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.38), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.white.opacity(0.14)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: tint.opacity(0.42), radius: 18, x: 0, y: 10)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct SecondaryGlassButtonStyle: ButtonStyle {
    var tint: Color = .white
    var height: CGFloat = 54
    var cornerRadius: CGFloat = 22

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.rounded(15, .bold))
            .foregroundColor(.white.opacity(0.92))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(tint.opacity(0.10))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.24), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct GlassIconButton: View {
    let systemName: String
    var tint: Color = .white
    var size: CGFloat = 42
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(tint)
                .frame(width: size, height: size)
                .background(
                    ZStack {
                        Circle().fill(.ultraThinMaterial)
                        Circle().fill(Color.white.opacity(0.08))
                    }
                )
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.52), Color.white.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Capsule tag

struct CapsuleTag: View {
    let text: String
    let icon: String?
    let tint: Color

    init(_ text: String, icon: String? = nil, tint: Color = .white) {
        self.text = text
        self.icon = icon
        self.tint = tint
    }

    var body: some View {
        HStack(spacing: 4) {
            if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 9.5, weight: .bold))
            }
            Text(text)
                .font(Theme.rounded(10.5, .bold))
                .lineLimit(1)
        }
        .foregroundColor(.white.opacity(0.92))
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Capsule().fill(tint.opacity(0.18)))
        .overlay(Capsule().stroke(tint.opacity(0.45), lineWidth: 0.8))
    }
}