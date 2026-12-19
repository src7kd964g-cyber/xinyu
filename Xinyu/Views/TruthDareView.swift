import SwiftUI
import UIKit

struct TruthDareView: View {
    @EnvironmentObject private var store: CoupleStore
    let onExit: () -> Void
    private let demoPreset: TruthDemoPreset?

    @State private var selectedKind: TaskKind = .truth
    @State private var selectedDifficulty: Difficulty = .basic
    @State private var currentTask: GameTask?
    @State private var recentIDs: [String] = []
    @State private var isDrawing = false
    @State private var currentPlayer = 0
    @State private var completedCount = 0
    @State private var showAgeGate = false
    @State private var didApplyDemo = false

    init(onExit: @escaping () -> Void, demoPreset: TruthDemoPreset? = nil) {
        self.onExit = onExit
        self.demoPreset = demoPreset
    }

    private var currentPlayerName: String {
        currentPlayer == 0 ? store.maleDisplayName : store.femaleDisplayName
    }

    private var currentRole: PlayerRole {
        currentPlayer == 0 ? .male : .female
    }

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    playerSwitcher
                    configPanel
                    taskArea
                    actionArea
                    hint
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            applyDemoPresetIfNeeded()
        }
        .fullScreenCover(isPresented: $showAgeGate) {
            AdultGateView(
                onAccept: {
                    store.unlockAdult()
                    showAgeGate = false
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                        selectedDifficulty = .adult
                        currentTask = nil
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
        HStack(spacing: 12) {
            GlassIconButton(systemName: "chevron.left", size: 42) {
                onExit()
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("真心话 · 大冒险")
                    .font(Theme.rounded(22, .heavy))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("\(store.maleDisplayName) ♥ \(store.femaleDisplayName)")
                    .font(Theme.rounded(12, .semibold))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            HStack(spacing: 5) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 11, weight: .bold))
                Text("\(completedCount) 完成")
                    .font(Theme.rounded(11.5, .bold))
            }
            .foregroundColor(.white.opacity(0.82))
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.10)))
            .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 0.8))
        }
    }

    // MARK: - Active player

    private var playerSwitcher: some View {
        HStack(spacing: 8) {
            playerButton(index: 0, role: .male, name: store.maleDisplayName)

            Image(systemName: "heart.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Palette.rose.opacity(0.9))

            playerButton(index: 1, role: .female, name: store.femaleDisplayName)
        }
    }

    private func playerButton(index: Int, role: PlayerRole, name: String) -> some View {
        Button {
            guard !isDrawing, currentPlayer != index else { return }
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                currentPlayer = index
            }
        } label: {
            PlayerBadgeView(
                role: role,
                name: name,
                isActive: currentPlayer == index,
                subtitle: currentPlayer == index ? "本轮抽题" : role.label,
                compact: true
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDrawing)
    }

    // MARK: - Controls

    private var configPanel: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(TaskKind.allCases) { kind in
                    kindPill(kind)
                }
            }

            HStack(spacing: 8) {
                ForEach(Difficulty.allCases) { difficulty in
                    difficultyPill(difficulty)
                }
            }
        }
        .padding(8)
        .glassCard(cornerRadius: 24, tint: selectedKind.tint, glow: false)
    }

    private func kindPill(_ kind: TaskKind) -> some View {
        let selected = selectedKind == kind

        return Button {
            selectKind(kind)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: kind.icon)
                    .font(.system(size: 12, weight: .bold))
                Text(kind.title)
                    .font(Theme.rounded(14, .bold))
            }
            .foregroundColor(selected ? Color.white : Color.white.opacity(0.56))
            .frame(maxWidth: .infinity)
            .frame(height: 42)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.white.opacity(selected ? 0.0 : 0.05))
                    if selected {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [kind.tint, kind.secondaryTint],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: kind.tint.opacity(0.35), radius: 8, x: 0, y: 4)
                    }
                }
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDrawing)
    }

    private func difficultyPill(_ difficulty: Difficulty) -> some View {
        let selected = selectedDifficulty == difficulty
        let locked = difficulty == .adult && !store.adultUnlocked

        return Button {
            selectDifficulty(difficulty)
        } label: {
            HStack(spacing: 4) {
                if locked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 9.5, weight: .bold))
                } else {
                    Image(systemName: difficulty.icon)
                        .font(.system(size: 10.5, weight: .bold))
                }
                Text(difficulty.title)
                    .font(Theme.rounded(13.5, .bold))
            }
            .foregroundColor(selected ? Color.white : Color.white.opacity(0.58))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .fill(Color.white.opacity(selected ? 0.0 : 0.05))
                    if selected {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [difficulty.tint, difficulty.tint.opacity(0.68)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: difficulty.tint.opacity(0.35), radius: 8, x: 0, y: 4)
                    }
                }
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDrawing)
    }

    // MARK: - Task card

    private var taskArea: some View {
        ZStack {
            if let task = currentTask {
                taskCard(task)
                    .id(task.id)
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.94).combined(with: .opacity).combined(with: .offset(y: 14)),
                            removal: .scale(scale: 0.97).combined(with: .opacity)
                        )
                    )
            } else {
                placeholderCard
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.48, dampingFraction: 0.82), value: currentTask)
    }

    private func taskCard(_ task: GameTask) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 7) {
                CapsuleTag(task.kind.title, icon: task.kind.icon, tint: task.kind.tint)
                CapsuleTag(task.difficulty.title, icon: task.difficulty.icon, tint: task.difficulty.tint)
                Spacer(minLength: 0)
                Text("TURN \(completedCount + 1)")
                    .font(Theme.rounded(9.5, .bold))
                    .tracking(1.5)
                    .foregroundColor(.white.opacity(0.36))
            }

            Text(task.text)
                .font(Theme.rounded(25, .bold))
                .foregroundColor(.white)
                .lineSpacing(7)
                .minimumScaleFactor(0.70)
                .lineLimit(8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(currentRole.tint.opacity(0.88))
                        .frame(width: 24, height: 24)
                    Text(initial(for: currentPlayerName, fallback: currentRole.initialFallback))
                        .font(Theme.rounded(10, .heavy))
                        .foregroundColor(.white)
                }

                Text("由 \(currentPlayerName) 来完成")
                    .font(Theme.rounded(12.5, .semibold))
                    .foregroundColor(.white.opacity(0.68))
                    .lineLimit(1)

                Spacer(minLength: 0)

                Image(systemName: "heart.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(task.difficulty.tint.opacity(0.65))
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, minHeight: 304, alignment: .topLeading)
        .glassCard(cornerRadius: 32, tint: task.difficulty.tint)
    }

    private var placeholderCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                selectedKind.tint.opacity(0.46),
                                selectedKind.secondaryTint.opacity(0.26)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                Image(systemName: selectedKind.icon)
                    .font(.system(size: 29, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 84, height: 84)
            .shadow(color: selectedKind.tint.opacity(0.4), radius: 18, x: 0, y: 8)

            VStack(spacing: 6) {
                Text("抽一张\(selectedKind.title)卡")
                    .font(Theme.rounded(22, .heavy))
                    .foregroundColor(.white)
                Text("已选「\(selectedDifficulty.fullTitle)」\n点击下方按钮，看看今天的心动题目。")
                    .font(Theme.rounded(13, .medium))
                    .foregroundColor(.white.opacity(0.58))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, minHeight: 304)
        .glassCard(cornerRadius: 32, tint: selectedDifficulty.tint)
    }

    // MARK: - Actions

    @ViewBuilder
    private var actionArea: some View {
        if let task = currentTask {
            HStack(spacing: 10) {
                Button {
                    replaceTask()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("换一题")
                    }
                    .font(Theme.rounded(14.5, .bold))
                    .foregroundColor(.white.opacity(0.9))
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(.ultraThinMaterial)
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(Color.white.opacity(0.08))
                        }
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Color.white.opacity(0.24), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                }
                .buttonStyle(ScaleButtonStyle())
                .frame(width: 114)
                .disabled(isDrawing)

                Button {
                    finishTask()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark.circle.fill")
                        Text("完成 · 换人")
                    }
                }
                .buttonStyle(PrimaryGlassButtonStyle(tint: task.difficulty.tint, height: 56))
                .disabled(isDrawing)
            }
        } else {
            Button {
                drawTask()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isDrawing ? "hourglass" : "sparkles")
                    Text(isDrawing ? "抽题中…" : "抽一张 · \(selectedKind.title)（\(selectedDifficulty.title)）")
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .buttonStyle(PrimaryGlassButtonStyle(tint: selectedDifficulty.tint, height: 58))
            .disabled(isDrawing)
            .opacity(isDrawing ? 0.68 : 1.0)
        }
    }

    private var hint: some View {
        Text("抽题会避开最近 80 条 · 18+ 仅对成年情侣开放")
            .font(Theme.rounded(11, .medium))
            .foregroundColor(.white.opacity(0.4))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 10)
    }

    // MARK: - Logic

    private func applyDemoPresetIfNeeded() {
        guard !didApplyDemo, let preset = demoPreset else { return }
        didApplyDemo = true

        completedCount = 2
        switch preset {
        case .truthBasic:
            selectedKind = .truth
            selectedDifficulty = .basic
            currentTask = TaskBank.shared.task(kind: .truth, difficulty: .basic, index: 3)
        case .truthMedium:
            selectedKind = .truth
            selectedDifficulty = .medium
            currentTask = TaskBank.shared.task(kind: .truth, difficulty: .medium, index: 2)
        case .truthAdult:
            selectedKind = .truth
            selectedDifficulty = .adult
            currentTask = TaskBank.shared.task(kind: .truth, difficulty: .adult, index: 3)
        case .dareMedium:
            selectedKind = .dare
            selectedDifficulty = .medium
            currentPlayer = 1
            currentTask = TaskBank.shared.task(kind: .dare, difficulty: .medium, index: 0)
        }
    }

    private func selectKind(_ kind: TaskKind) {
        guard kind != selectedKind, !isDrawing else { return }
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            selectedKind = kind
            currentTask = nil
        }
    }

    private func selectDifficulty(_ difficulty: Difficulty) {
        guard !isDrawing else { return }

        if difficulty == .adult && !store.adultUnlocked {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            showAgeGate = true
            return
        }

        guard difficulty != selectedDifficulty else { return }
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            selectedDifficulty = difficulty
            currentTask = nil
        }
    }

    private func drawTask() {
        guard !isDrawing else { return }

        if selectedDifficulty == .adult && !store.adultUnlocked {
            showAgeGate = true
            return
        }

        isDrawing = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            let next = pickNextTask()

            withAnimation(.spring(response: 0.50, dampingFraction: 0.80)) {
                currentTask = next
            }

            recordRecent(next)
            isDrawing = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func replaceTask() {
        guard !isDrawing else { return }
        isDrawing = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            let next = pickNextTask()

            withAnimation(.spring(response: 0.46, dampingFraction: 0.82)) {
                currentTask = next
            }

            recordRecent(next)
            isDrawing = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }

    private func pickNextTask() -> GameTask? {
        TaskBank.shared.randomTask(
            kind: selectedKind,
            difficulty: selectedDifficulty,
            excluding: Set(recentIDs)
        )
    }

    private func recordRecent(_ task: GameTask?) {
        guard let task = task else { return }
        recentIDs.append(task.id)
        if recentIDs.count > 80 {
            recentIDs.removeFirst(recentIDs.count - 80)
        }
    }

    private func finishTask() {
        guard !isDrawing else { return }
        completedCount += 1
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.spring(response: 0.42, dampingFraction: 0.84)) {
            currentPlayer = 1 - currentPlayer
            currentTask = nil
        }
    }

    private func initial(for name: String, fallback: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : String(trimmed.prefix(1))
    }
}