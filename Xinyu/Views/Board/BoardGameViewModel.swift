import SwiftUI
import Foundation
import Combine
import UIKit

struct BoardTaskContext: Identifiable {
    let id = UUID()
    let tile: Int
    let playerIndex: Int
    let isLanded: Bool
    var initialDifficulty: Difficulty = .basic
}

final class BoardGameViewModel: ObservableObject {
    @Published var maleName: String = "男生"
    @Published var femaleName: String = "女生"
    @Published var malePosition: Int = 0
    @Published var femalePosition: Int = 0
    @Published var currentPlayer: Int = 0
    @Published var diceValue: Int = 5
    @Published var isRolling: Bool = false
    @Published var isMoving: Bool = false
    @Published var activeTask: BoardTaskContext?
    @Published var winner: Int?
    @Published var maleRolls: Int = 0
    @Published var femaleRolls: Int = 0
    @Published var statusMessage: String = "点击骰子，向第 64 格出发"

    private var isConfigured = false
    private var gameGeneration = 0

    func configure(maleName: String, femaleName: String) {
        self.maleName = maleName
        self.femaleName = femaleName
        if !isConfigured {
            isConfigured = true
            statusMessage = "轮到 \(maleName) 了，点击骰子出发"
        }
    }

    func playerName(at index: Int) -> String {
        index == 0 ? maleName : femaleName
    }

    func playerRole(at index: Int) -> PlayerRole {
        index == 0 ? .male : .female
    }

    func position(for index: Int) -> Int {
        index == 0 ? malePosition : femalePosition
    }

    func rolls(for index: Int) -> Int {
        index == 0 ? maleRolls : femaleRolls
    }

    private func setPosition(_ value: Int, for index: Int) {
        if index == 0 {
            malePosition = value
        } else {
            femalePosition = value
        }
    }

    var currentPlayerName: String {
        playerName(at: currentPlayer)
    }

    var currentRole: PlayerRole {
        playerRole(at: currentPlayer)
    }

    var canRoll: Bool {
        !isRolling && !isMoving && activeTask == nil && winner == nil
    }

    var isBusy: Bool {
        isRolling || isMoving
    }

    // MARK: - Roll

    func roll() {
        guard canRoll else { return }

        let player = currentPlayer
        let generation = gameGeneration
        isRolling = true
        if player == 0 {
            maleRolls += 1
        } else {
            femaleRolls += 1
        }
        statusMessage = "\(playerName(at: player)) 正在掷骰子…"
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        Task { @MainActor [weak self] in
            guard let self = self else { return }

            let started = Date()
            while Date().timeIntervalSince(started) < 0.62 {
                guard self.gameGeneration == generation else { return }
                self.diceValue = Int.random(in: 1...6)
                try? await Task.sleep(nanoseconds: 70_000_000)
            }

            guard self.gameGeneration == generation else { return }
            let rolled = Int.random(in: 1...6)
            self.diceValue = rolled
            self.isRolling = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)

            await self.move(player: player, steps: rolled, generation: generation)
        }
    }

    @MainActor
    private func move(player: Int, steps: Int, generation: Int) async {
        guard gameGeneration == generation else { return }
        isMoving = true

        let startPosition = position(for: player)
        var path: [Int] = []
        var cursor = startPosition

        if cursor + steps <= BoardLayout.tileCount - 1 {
            for _ in 0..<steps {
                cursor += 1
                path.append(cursor)
            }
        } else {
            // Bounce back from the finish tile when the roll overshoots.
            while cursor < BoardLayout.tileCount - 1 {
                cursor += 1
                path.append(cursor)
            }
            var remainingBounce = steps - path.count
            while remainingBounce > 0 {
                cursor -= 1
                path.append(cursor)
                remainingBounce -= 1
            }
        }

        statusMessage = "\(playerName(at: player)) 掷出 \(steps) 点，前进！"

        for tile in path {
            try? await Task.sleep(nanoseconds: 160_000_000)
            guard gameGeneration == generation else { return }
            withAnimation(.spring(response: 0.26, dampingFraction: 0.78)) {
                self.setPosition(tile, for: player)
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }

        try? await Task.sleep(nanoseconds: 240_000_000)
        guard gameGeneration == generation else { return }

        let landed = position(for: player)
        isMoving = false

        if landed == BoardLayout.tileCount - 1 {
            statusMessage = "\(playerName(at: player)) 抵达第 64 格！完成任务就能获胜"
        } else if startPosition + steps > BoardLayout.tileCount - 1 {
            statusMessage = "超过终点会回弹，\(playerName(at: player)) 停在第 \(landed + 1) 格"
        } else {
            statusMessage = "\(playerName(at: player)) 停在第 \(landed + 1) 格，完成任务吧"
        }

        activeTask = BoardTaskContext(tile: landed, playerIndex: player, isLanded: true)
    }

    // MARK: - Tasks & turns

    func openPreview(tile: Int) {
        guard !isBusy, activeTask == nil, winner == nil else { return }
        activeTask = BoardTaskContext(tile: tile, playerIndex: currentPlayer, isLanded: false)
    }

    func closePreview() {
        guard let context = activeTask, !context.isLanded else { return }
        activeTask = nil
    }

    func completeActiveTask() {
        guard let context = activeTask else { return }

        if !context.isLanded {
            activeTask = nil
            return
        }

        activeTask = nil

        if context.tile == BoardLayout.tileCount - 1 {
            winner = context.playerIndex
            statusMessage = "\(playerName(at: context.playerIndex)) 抵达终点，赢下这一局！"
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            return
        }

        currentPlayer = 1 - context.playerIndex
        statusMessage = "轮到 \(currentPlayerName) 了，点击骰子继续"
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func reset() {
        gameGeneration += 1
        malePosition = 0
        femalePosition = 0
        currentPlayer = 0
        diceValue = 5
        isRolling = false
        isMoving = false
        activeTask = nil
        winner = nil
        maleRolls = 0
        femaleRolls = 0
        statusMessage = "轮到 \(maleName) 了，点击骰子出发"
    }

    // MARK: - Simulator preview states

    func applyDemo(_ preset: BoardDemoPreset) {
        switch preset {
        case .midgame:
            malePosition = 11
            femalePosition = 8
            currentPlayer = 0
            diceValue = 5
            maleRolls = 3
            femaleRolls = 2
            statusMessage = "轮到 \(maleName) 了，点击骰子继续"
        case .preview(let tile):
            malePosition = 15
            femalePosition = 9
            currentPlayer = 0
            diceValue = 4
            maleRolls = 4
            femaleRolls = 2
            statusMessage = "轮到 \(maleName) 了，点击骰子继续"
            scheduleDemoTask(BoardTaskContext(tile: tile, playerIndex: 0, isLanded: false))
        case .landed(let tile, let initialDifficulty):
            malePosition = tile
            femalePosition = 8
            currentPlayer = 0
            diceValue = 3
            maleRolls = 6
            femaleRolls = 3
            statusMessage = "\(maleName) 停在第 \(tile + 1) 格，完成任务吧"
            scheduleDemoTask(
                BoardTaskContext(
                    tile: tile,
                    playerIndex: 0,
                    isLanded: true,
                    initialDifficulty: initialDifficulty
                )
            )
        case .winner(let player):
            if player == 0 {
                malePosition = BoardLayout.tileCount - 1
                femalePosition = 45
            } else {
                femalePosition = BoardLayout.tileCount - 1
                malePosition = 45
            }
            maleRolls = 9
            femaleRolls = 8
            currentPlayer = player
            winner = player
            statusMessage = "\(playerName(at: player)) 抵达终点，赢下这一局！"
        }
    }

    private func scheduleDemoTask(_ context: BoardTaskContext) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            guard let self = self, self.winner == nil else { return }
            self.activeTask = context
        }
    }
}