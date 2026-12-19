import SwiftUI

struct AdultGateView: View {
    let onAccept: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    HStack {
                        GlassIconButton(systemName: "xmark", size: 42) {
                            onCancel()
                        }
                        Spacer()
                        CapsuleTag("18+ · 亲密限定", icon: "lock.fill", tint: Palette.adult)
                        Spacer()
                        Color.clear.frame(width: 42, height: 42)
                    }

                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Palette.adult, Palette.violet],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 108, height: 108)
                        Circle()
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                            .frame(width: 108, height: 108)
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 40, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .shadow(color: Palette.adult.opacity(0.48), radius: 26, x: 0, y: 12)
                    .padding(.top, 4)

                    VStack(spacing: 8) {
                        Text("在开启之前\n先确认两件事")
                            .font(Theme.rounded(31, .heavy))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineSpacing(3)
                        Text("18+ 档位只对成年情侣开放")
                            .font(Theme.rounded(14, .medium))
                            .foregroundColor(.white.opacity(0.58))
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        ruleRow(
                            icon: "checkmark.seal.fill",
                            title: "双方都已年满 18 岁",
                            detail: "如果不确定，请先选择基础或中等档位。"
                        )
                        Divider().background(Color.white.opacity(0.12))
                        ruleRow(
                            icon: "hand.raised.fill",
                            title: "彼此自愿，随时可以说停",
                            detail: "任何一方不舒服，都可以立刻跳过或换题。"
                        )
                        Divider().background(Color.white.opacity(0.12))
                        ruleRow(
                            icon: "heart.fill",
                            title: "亲密向内容，不含露骨描写",
                            detail: "以暧昧、拥抱、亲吻和悄悄话为主。"
                        )
                    }
                    .padding(18)
                    .glassCard(cornerRadius: 28, tint: Palette.adult)

                    Button {
                        onAccept()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "lock.open.fill")
                            Text("双方已成年，继续开启")
                        }
                    }
                    .buttonStyle(PrimaryGlassButtonStyle(tint: Palette.adult, height: 58))

                    Button {
                        onCancel()
                    } label: {
                        Text("暂不开启")
                    }
                    .buttonStyle(SecondaryGlassButtonStyle(tint: .white, height: 52))

                    Text("可在首页右上角设置中，随时重新锁定 18+ 内容。")
                        .font(Theme.rounded(11.5, .medium))
                        .foregroundColor(.white.opacity(0.46))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)
                .padding(.bottom, 30)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func ruleRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Palette.adult.opacity(0.20))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Palette.adult)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(Theme.rounded(15, .bold))
                    .foregroundColor(.white)
                Text(detail)
                    .font(Theme.rounded(12, .medium))
                    .foregroundColor(.white.opacity(0.56))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}