import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: CoupleStore
    @State private var activeRoute: GameRoute?
    @State private var showSettings = false
    @State private var floatArt = false

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    topBar
                    heroSection
                    statusPill
                    moduleCards
                    footerNote
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $activeRoute) { route in
            CoupleEntryFlow(route: route)
                .environmentObject(store)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheetView()
                .environmentObject(store)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            guard !floatArt else { return }
            withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) {
                floatArt = true
            }
        }
    }

    // MARK: - Header

    private var topBar: some View {
        HStack(spacing: 10) {
            Image("AppMark")
                .resizable()
                .scaledToFill()
                .frame(width: 38, height: 38)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.35), lineWidth: 0.8)
                )
                .shadow(color: Palette.pink.opacity(0.38), radius: 10, x: 0, y: 5)

            VStack(alignment: .leading, spacing: 1) {
                Text("心屿")
                    .font(Theme.rounded(22, .heavy))
                    .foregroundColor(.white)
                Text("COUPLE PLAY")
                    .font(Theme.rounded(9, .bold))
                    .tracking(2.0)
                    .foregroundColor(.white.opacity(0.46))
            }

            Spacer()

            GlassIconButton(systemName: "gearshape.fill", size: 40) {
                showSettings = true
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Palette.pink.opacity(0.34), Palette.violet.opacity(0.12), Color.clear],
                            center: .center,
                            startRadius: 8,
                            endRadius: 130
                        )
                    )
                    .frame(width: 280, height: 220)
                    .blur(radius: 14)

                Image("HeroHearts")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 168, height: 168)
                    .offset(y: floatArt ? -6 : 6)
                    .rotationEffect(.degrees(floatArt ? 2.0 : -2.0))
                    .shadow(color: Palette.pink.opacity(0.28), radius: 22, x: 0, y: 12)
            }
            .frame(height: 168)

            Text("只属于你们的\n心动游戏室")
                .font(Theme.rounded(31, .heavy))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white, Color(hex: 0xFFD8E7), Color(hex: 0xCFC8FF)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("把没说出口的话，和没做完的事，\n都放进两个人的小宇宙。")
                .font(Theme.rounded(13.5, .medium))
                .foregroundColor(.white.opacity(0.58))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.top, 2)
        }
    }

    // MARK: - Couple status

    private var statusPill: some View {
        Button {
            showSettings = true
        } label: {
            HStack(spacing: 10) {
                if store.hasNames {
                    HStack(spacing: -8) {
                        smallAvatar(role: .male, name: store.maleDisplayName)
                            .zIndex(1)
                        smallAvatar(role: .female, name: store.femaleDisplayName)
                    }
                } else {
                    ZStack {
                        Circle()
                            .fill(Palette.violet.opacity(0.26))
                            .frame(width: 36, height: 36)
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.white)
                    }
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text(store.hasNames ? "\(store.maleDisplayName) ♥ \(store.femaleDisplayName)" : "先输入彼此昵称")
                        .font(Theme.rounded(14.5, .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text(store.hasNames ? "已就位 · 点这里可以修改昵称" : "进入任一游戏前，都会先确认你们的称呼")
                        .font(Theme.rounded(11, .medium))
                        .foregroundColor(.white.opacity(0.52))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white.opacity(0.42))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 22, tint: store.hasNames ? Palette.rose : Palette.violet, glow: false)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private func smallAvatar(role: PlayerRole, name: String) -> some View {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let initial = trimmed.isEmpty ? role.initialFallback : String(trimmed.prefix(1))

        return ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [role.tint, role.secondaryTint],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(initial)
                .font(Theme.rounded(12, .heavy))
                .foregroundColor(.white)
        }
        .frame(width: 34, height: 34)
        .overlay(Circle().stroke(Color.white.opacity(0.8), lineWidth: 1.5))
        .shadow(color: role.tint.opacity(0.4), radius: 6, x: 0, y: 3)
    }

    // MARK: - Modules

    private var moduleCards: some View {
        VStack(spacing: 14) {
            truthDareCard
            boardCard
        }
    }

    private var truthDareCard: some View {
        Button {
            activeRoute = .truthDare
        } label: {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .top) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Palette.pink, Palette.violet],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "bubble.left.and.bubble.right.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 56, height: 56)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: Palette.pink.opacity(0.45), radius: 14, x: 0, y: 7)

                    Spacer()

                    HStack(spacing: 5) {
                        Text("500 + 500")
                            .font(Theme.rounded(11, .bold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(0.82))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.10)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("真心话 · 大冒险")
                        .font(Theme.rounded(23, .heavy))
                        .foregroundColor(.white)
                    Text("500 条真心话 + 500 条大冒险，三档尺度随心切换。")
                        .font(Theme.rounded(13, .medium))
                        .foregroundColor(.white.opacity(0.62))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(spacing: 7) {
                    CapsuleTag("基础 200", tint: Palette.mint)
                    CapsuleTag("中等 200", tint: Palette.violet)
                    CapsuleTag("18+ 100", tint: Palette.adult)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28, tint: Palette.pink)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var boardCard: some View {
        Button {
            activeRoute = .board
        } label: {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .top) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Palette.blue, Palette.violet],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "square.grid.3x3.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 56, height: 56)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: Palette.blue.opacity(0.45), radius: 14, x: 0, y: 7)

                    Spacer()

                    HStack(spacing: 5) {
                        Text("64 格棋盘")
                            .font(Theme.rounded(11, .bold))
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10, weight: .bold))
                    }
                    .foregroundColor(.white.opacity(0.82))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.10)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text("情侣飞行棋")
                        .font(Theme.rounded(23, .heavy))
                        .foregroundColor(.white)
                    Text("掷骰子前进，每一格都藏着三档不同的小任务。")
                        .font(Theme.rounded(13, .medium))
                        .foregroundColor(.white.opacity(0.62))
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(spacing: 7) {
                    CapsuleTag("双人对战", tint: Palette.blue)
                    CapsuleTag("8×8 大棋盘", tint: Palette.cyan)
                    CapsuleTag("共享题库", tint: Palette.violet)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: 28, tint: Palette.blue)
        }
        .buttonStyle(ScaleButtonStyle())
    }

    private var footerNote: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.fill")
                .font(.system(size: 9.5, weight: .bold))
            Text("18+ 为亲密限定档 · 需成年情侣确认后开启")
                .font(Theme.rounded(11, .medium))
        }
        .foregroundColor(.white.opacity(0.42))
        .padding(.top, 2)
    }
}