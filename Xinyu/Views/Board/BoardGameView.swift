import SwiftUI

struct BoardGameView: View {
    @EnvironmentObject private var store: CoupleStore
    let onExit: () -> Void
    private let demoPreset: BoardDemoPreset?

    @StateObject private var vm = BoardGameViewModel()
    @State private var showResetConfirm = false
    @State private var didApplyDemo = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 8)

    init(onExit: @escaping () -> Void, demoPreset: BoardDemoPreset? = nil) {
        self.onExit = onExit
        self.demoPreset = demoPreset
    }

    var body: some View {
        ZStack {
            AuroraBackground()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    header
                    turnBar
                    boardView
                    controlDock
                    tipText
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
                .padding(.bottom, 28)
            }

            if let winner = vm.winner {
                WinnerOverlayView(
                    role: vm.playerRole(at: winner),
                    name: vm.playerName(at: winner),
                    rolls: vm.rolls(for: winner),
                    onRestart: {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                            vm.reset()
                        }
                    },
                    onExit: onExit
                )
                .transition(.opacity.combined(with: .scale(scale: 1.03)))
                .zIndex(10)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            vm.configure(
                maleName: store.maleDisplayName,
                femaleName: store.femaleDisplayName
            )
            guard !didApplyDemo, let preset = demoPreset else { return }
            didApplyDemo = true
            vm.applyDemo(preset)
        }
        .sheet(item: $vm.activeTask) { context in
            BoardTaskSheetView(
                context: context,
                playerName: vm.playerName(at: context.playerIndex),
                nextName: vm.playerName(at: context.isLanded ? 1 - context.playerIndex : context.playerIndex),
                onFinish: {
                    vm.completeActiveTask()
                },
                onClosePreview: {
                    vm.closePreview()
                }
            )
            .environmentObject(store)
            .presentationDetents([.fraction(0.82)])
            .presentationDragIndicator(context.isLanded ? .hidden : .visible)
        }
        .alert("重新开始这一局？", isPresented: $showResetConfirm) {
            Button("重新开始", role: .destructive) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    vm.reset()
                }
            }
            Button("继续下棋", role: .cancel) {}
        } message: {
            Text("两位棋子的位置和已掷次数都会回到起点。")
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            GlassIconButton(systemName: "chevron.left", size: 42) {
                onExit()
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("情侣飞行棋")
                    .font(Theme.rounded(22, .heavy))
                    .foregroundColor(.white)
                Text("\(store.maleDisplayName) ♥ \(store.femaleDisplayName)")
                    .font(Theme.rounded(12, .semibold))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(1)
            }

            Spacer(minLength: 0)

            GlassIconButton(systemName: "arrow.counterclockwise", size: 40) {
                showResetConfirm = true
            }
        }
    }

    // MARK: - Turn bar

    private var turnBar: some View {
        HStack(spacing: 8) {
            PlayerBadgeView(
                role: .male,
                name: store.maleDisplayName,
                isActive: vm.currentPlayer == 0 && vm.winner == nil,
                subtitle: "第 \(vm.malePosition + 1) 格",
                compact: true
            )

            Image(systemName: "heart.fill")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Palette.rose.opacity(0.9))

            PlayerBadgeView(
                role: .female,
                name: store.femaleDisplayName,
                isActive: vm.currentPlayer == 1 && vm.winner == nil,
                subtitle: "第 \(vm.femalePosition + 1) 格",
                compact: true
            )
        }
    }

    // MARK: - 8 x 8 board

    private var boardView: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(0..<BoardLayout.tileCount, id: \.self) { gridIndex in
                let tile = BoardLayout.tileIndex(forGridIndex: gridIndex)
                BoardCellView(
                    tile: tile,
                    currentPlayer: vm.currentPlayer,
                    maleOnTile: vm.malePosition == tile,
                    femaleOnTile: vm.femalePosition == tile,
                    maleName: store.maleDisplayName,
                    femaleName: store.femaleDisplayName,
                    isActiveTurn: vm.winner == nil && !vm.isBusy
                )
                .onTapGesture {
                    vm.openPreview(tile: tile)
                }
            }
        }
        .padding(8)
        .glassCard(cornerRadius: 28, tint: Palette.violet, glow: true)
    }

    // MARK: - Dice dock

    private var controlDock: some View {
        VStack(spacing: 12) {
            HStack(spacing: 14) {
                DiceView(
                    value: vm.diceValue,
                    isRolling: vm.isRolling,
                    tint: vm.currentRole.tint
                )

                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(vm.winner == nil ? vm.currentRole.tint : Palette.gold)
                            .frame(width: 7, height: 7)
                        Text(vm.winner == nil ? "\(vm.currentPlayerName) 的回合" : "本局结束")
                            .font(Theme.rounded(16, .bold))
                            .foregroundColor(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }

                    Text(vm.statusMessage)
                        .font(Theme.rounded(12, .medium))
                        .foregroundColor(.white.opacity(0.58))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            }

            Button {
                vm.roll()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: vm.isRolling ? "hourglass" : "sparkles")
                    Text(vm.isRolling ? "骰子飞舞中…" : vm.isMoving ? "棋子前进中…" : "掷骰子")
                }
            }
            .buttonStyle(PrimaryGlassButtonStyle(tint: vm.currentRole.tint, height: 54))
            .disabled(!vm.canRoll)
            .opacity(vm.canRoll ? 1.0 : 0.5)
        }
        .padding(16)
        .glassCard(cornerRadius: 28, tint: vm.currentRole.tint, glow: false)
    }

    private var tipText: some View {
        Text("到第 64 格并完成任务即获胜 · 超过终点会回弹 · 点格子可预览任务")
            .font(Theme.rounded(11, .medium))
            .foregroundColor(.white.opacity(0.45))
            .multilineTextAlignment(.center)
            .padding(.horizontal, 6)
    }
}