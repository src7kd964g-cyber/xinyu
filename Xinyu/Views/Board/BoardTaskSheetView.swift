import SwiftUI
import UIKit

struct BoardTaskSheetView: View {
    let context: BoardTaskContext
    let playerName: String
    let nextName: String
    let onFinish: () -> Void
    let onClosePreview: () -> Void

    @EnvironmentObject private var store: CoupleStore
    @State private var selectedDifficulty: Difficulty = .basic
    @State private var showAgeGate = false

    init(
        context: BoardTaskContext,
        playerName: String,
        nextName: String,
        onFinish: @escaping () -> Void,
        onClosePreview: @escaping () -> Void
    ) {
        self.context = context
        self.playerName = playerName
        self.nextName = nextName
        self.onFinish = onFinish
        self.onClosePreview = onClosePreview
        _selectedDifficulty = State(initialValue: context.initialDifficulty)
    }

    private var tileNumber: Int {
        context.tile + 1
    }

    private var kind: TaskKind {
        BoardTaskProvider.shared.kind(forTile: context.tile)
    }

    private var task: GameTask? {
        BoardTaskProvider.shared.task(tile: context.tile, difficulty: selectedDifficulty)
    }

    private var isFinishTile: Bool {
        context.tile == BoardLayout.tileCount - 1
    }

    private var playerRole: PlayerRole {
        context.playerIndex == 0 ? .male : .female
    }

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    difficultyMenu
                    taskCard
                    actions
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 26)
            }
        }
        .preferredColorScheme(.dark)
        .interactiveDismissDisabled(context.isLanded)
        .fullScreenCover(isPresented: $showAgeGate) {
            AdultGateView(
                onAccept: {
                    store.unlockAdult()
                    showAgeGate = false
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedDifficulty = .adult
                    }
                },
                onCancel: {
                    showAgeGate = false
                }
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(context.isLanded ? "第 \(tileNumber) 格 · 停下啦" : "第 \(tileNumber) 格 · 任务预览")
                    .font(Theme.rounded(11.5, .bold))
                    .tracking(1.4)
                    .foregroundColor(selectedDifficulty.tint)

                Text("\(kind.title)任务卡")
                    .font(Theme.rounded(28, .heavy))
                    .foregroundColor(.white)

                HStack(spacing: 6) {
                    Circle()
                        .fill(context.isLanded ? playerRole.tint : Color.white.opacity(0.45))
                        .frame(width: 7, height: 7)
                    Text(
                        context.isLanded
                            ? "由 \(playerName) 来完成"
                            : "当前玩家：\(playerName) · 仅预览"
                    )
                    .font(Theme.rounded(12.5, .semibold))
                    .foregroundColor(.white.opacity(0.6))
                    .lineLimit(1)
                }
            }

            Spacer(minLength: 0)

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [kind.tint, kind.secondaryTint],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: kind.icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 56, height: 56)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
            .shadow(color: kind.tint.opacity(0.4), radius: 12, x: 0, y: 6)
        }
    }

    // MARK: - Difficulty dropdown

    private var difficultyMenu: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("本格任务等级 · 点这里切换")
                .font(Theme.rounded(11.5, .bold))
                .foregroundColor(.white.opacity(0.5))
                .padding(.leading, 4)

            Menu {
                ForEach(Difficulty.allCases) { difficulty in
                    Button {
                        requestDifficulty(difficulty)
                    } label: {
                        if difficulty == selectedDifficulty {
                            Label(difficulty.fullTitle, systemImage: "checkmark.circle.fill")
                        } else {
                            Label(difficulty.fullTitle, systemImage: difficulty.icon)
                        }
                    }
                }
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(selectedDifficulty.tint.opacity(0.22))
                            .frame(width: 40, height: 40)
                        Image(systemName: selectedDifficulty.icon)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(selectedDifficulty.tint)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedDifficulty.fullTitle)
                            .font(Theme.rounded(16, .bold))
                            .foregroundColor(.white)
                        Text(selectedDifficulty.summary)
                            .font(Theme.rounded(11, .medium))
                            .foregroundColor(.white.opacity(0.52))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(selectedDifficulty.tint)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(selectedDifficulty.tint.opacity(0.14))
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(selectedDifficulty.tint.opacity(0.52), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .buttonStyle(ScaleButtonStyle())
        }
    }

    // MARK: - Task card

    private var taskCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 7) {
                CapsuleTag(kind.title, icon: kind.icon, tint: kind.tint)
                CapsuleTag(selectedDifficulty.title, icon: selectedDifficulty.icon, tint: selectedDifficulty.tint)
                Spacer(minLength: 0)
                Text("共享题库")
                    .font(Theme.rounded(10, .bold))
                    .tracking(1.0)
                    .foregroundColor(.white.opacity(0.36))
            }

            if let task = task {
                Text(task.text)
                    .font(Theme.rounded(23, .bold))
                    .foregroundColor(.white)
                    .lineSpacing(7)
                    .minimumScaleFactor(0.76)
                    .lineLimit(7)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .id(selectedDifficulty)
            } else {
                Text("题库暂时没有加载成功，请重新打开应用。")
                    .font(Theme.rounded(18, .bold))
                    .foregroundColor(.white.opacity(0.7))
            }

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                Image(systemName: "arrow.triangle.2.circlepath")
                    .font(.system(size: 10, weight: .bold))
                Text("基础 / 中等 / 18+ 各对应一道不同任务")
                    .font(Theme.rounded(11, .medium))
            }
            .foregroundColor(.white.opacity(0.44))
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 192, alignment: .topLeading)
        .glassCard(cornerRadius: 26, tint: selectedDifficulty.tint)
        .animation(.easeInOut(duration: 0.2), value: selectedDifficulty)
    }

    // MARK: - Actions

    @ViewBuilder
    private var actions: some View {
        if context.isLanded {
            VStack(spacing: 10) {
                Button {
                    onFinish()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: isFinishTile ? "crown.fill" : "checkmark.circle.fill")
                        Text(
                            isFinishTile
                                ? "完成任务 · 赢下这一局"
                                : "完成了 · 换 \(nextName)"
                        )
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                }
                .buttonStyle(
                    PrimaryGlassButtonStyle(
                        tint: isFinishTile ? Palette.gold : selectedDifficulty.tint,
                        height: 56
                    )
                )

                if !isFinishTile {
                    Button {
                        onFinish()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "forward.end.fill")
                            Text("跳过任务 · 换 \(nextName)")
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    }
                    .buttonStyle(SecondaryGlassButtonStyle(tint: .white, height: 48, cornerRadius: 18))
                }
            }
        } else {
            VStack(spacing: 10) {
                Button {
                    onClosePreview()
                } label: {
                    Label("收起预览", systemImage: "chevron.down")
                }
                .buttonStyle(PrimaryGlassButtonStyle(tint: selectedDifficulty.tint, height: 54))

                Text("下棋时，棋子停在哪一格，就完成那一格当前等级的任务。")
                    .font(Theme.rounded(11.5, .medium))
                    .foregroundColor(.white.opacity(0.42))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
            }
        }
    }

    // MARK: - Difficulty logic

    private func requestDifficulty(_ difficulty: Difficulty) {
        guard difficulty != selectedDifficulty else { return }

        if difficulty == .adult && !store.adultUnlocked {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showAgeGate = true
            return
        }

        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedDifficulty = difficulty
        }
    }
}