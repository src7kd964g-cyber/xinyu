import SwiftUI
import Foundation
import UIKit

struct WinnerOverlayView: View {
    let role: PlayerRole
    let name: String
    let rolls: Int
    let onRestart: () -> Void
    let onExit: () -> Void

    @State private var appear = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea()

            HeartConfettiView()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [role.tint.opacity(0.96), role.secondaryTint.opacity(0.58)],
                                center: .center,
                                startRadius: 6,
                                endRadius: 58
                            )
                        )
                    Circle()
                        .stroke(Color.white.opacity(0.55), lineWidth: 1)
                    Image(systemName: "crown.fill")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.white)
                }
                .frame(width: 104, height: 104)
                .shadow(color: role.tint.opacity(0.55), radius: 22, x: 0, y: 10)
                .scaleEffect(pulse ? 1.04 : 0.97)

                VStack(spacing: 5) {
                    Text("\(name) 赢了这一局")
                        .font(Theme.rounded(27, .heavy))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                    Text("爱意已经抵达第 64 格")
                        .font(Theme.rounded(14.5, .medium))
                        .foregroundColor(.white.opacity(0.58))
                }

                HStack(spacing: 9) {
                    statChip(icon: "sparkles", text: "掷骰子 \(rolls) 次")
                    statChip(icon: "flag.fill", text: "到达 64 格")
                }

                VStack(spacing: 10) {
                    Button {
                        onRestart()
                    } label: {
                        Label("再来一局", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(PrimaryGlassButtonStyle(tint: role.tint, height: 54))

                    Button {
                        onExit()
                    } label: {
                        Text("回到首页")
                    }
                    .buttonStyle(SecondaryGlassButtonStyle(tint: .white, height: 48, cornerRadius: 18))
                }
                .padding(.top, 2)
            }
            .padding(24)
            .frame(maxWidth: 336)
            .glassCard(cornerRadius: 34, tint: role.tint, glow: true)
            .padding(.horizontal, 24)
            .scaleEffect(appear ? 1.0 : 0.86)
            .opacity(appear ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.78)) {
                appear = true
            }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private func statChip(icon: String, text: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 10, weight: .bold))
            Text(text)
                .font(Theme.rounded(12, .bold))
        }
        .foregroundColor(.white.opacity(0.82))
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Capsule().fill(Color.white.opacity(0.10)))
        .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
    }
}

private struct HeartConfettiView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate
                let palette: [Color] = [Palette.pink, Palette.violet, Palette.blue, Palette.gold, Palette.rose]

                for i in 0..<30 {
                    let seed = Double(i)
                    let speed = 42.0 + (seed * 7.0).truncatingRemainder(dividingBy: 5.0) * 11.0
                    let normalizedX = (seed * 61.7 + 13.0).truncatingRemainder(dividingBy: 100.0) / 100.0
                    let rawY = (time * speed + seed * 59.0).truncatingRemainder(dividingBy: Double(size.height + 80.0))
                    let y = CGFloat(rawY) - 40.0
                    let x = CGFloat(normalizedX) * size.width + CGFloat(sin(time * 1.2 + seed)) * 16.0
                    let rotation = time * (0.6 + seed.truncatingRemainder(dividingBy: 3.0) * 0.25) + seed

                    var piece = context
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: Angle(radians: rotation))

                    let width = CGFloat(5.0 + seed.truncatingRemainder(dividingBy: 3.0))
                    let height = width * 2.1
                    let rect = CGRect(x: -width / 2.0, y: -height / 2.0, width: width, height: height)
                    piece.fill(
                        Path(roundedRect: rect, cornerRadius: width / 2.2),
                        with: .color(palette[i % palette.count].opacity(0.78))
                    )
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}