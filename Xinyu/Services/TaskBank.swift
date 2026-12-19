import Foundation

/// Loads the single shared task bank used by both Truth or Dare and the board game.
final class TaskBank {
    static let shared = TaskBank()

    private var storage: [TaskKind: [Difficulty: [String]]] = [:]

    private init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "tasks", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let raw = try? JSONDecoder().decode([String: [String: [String]]].self, from: data) else {
            print("TaskBank: unable to load tasks.json")
            return
        }

        for kind in TaskKind.allCases {
            var tiers: [Difficulty: [String]] = [:]
            for difficulty in Difficulty.allCases {
                tiers[difficulty] = raw[kind.rawValue]?[difficulty.rawValue] ?? []
            }
            storage[kind] = tiers
        }
    }

    func texts(kind: TaskKind, difficulty: Difficulty) -> [String] {
        storage[kind]?[difficulty] ?? []
    }

    func count(kind: TaskKind, difficulty: Difficulty) -> Int {
        texts(kind: kind, difficulty: difficulty).count
    }

    var totalCount: Int {
        var total = 0
        for kind in TaskKind.allCases {
            for difficulty in Difficulty.allCases {
                total += count(kind: kind, difficulty: difficulty)
            }
        }
        return total
    }

    func task(kind: TaskKind, difficulty: Difficulty, index: Int) -> GameTask? {
        let list = texts(kind: kind, difficulty: difficulty)
        guard !list.isEmpty else { return nil }
        let safeIndex = ((index % list.count) + list.count) % list.count
        return GameTask(kind: kind, difficulty: difficulty, index: safeIndex, text: list[safeIndex])
    }

    func randomTask(kind: TaskKind, difficulty: Difficulty, excluding: Set<String> = []) -> GameTask? {
        let list = texts(kind: kind, difficulty: difficulty)
        guard !list.isEmpty else { return nil }

        var candidates: [GameTask] = []
        candidates.reserveCapacity(list.count)
        for (index, text) in list.enumerated() {
            let candidate = GameTask(kind: kind, difficulty: difficulty, index: index, text: text)
            if !excluding.contains(candidate.id) {
                candidates.append(candidate)
            }
        }

        if let picked = candidates.randomElement() {
            return picked
        }

        guard let fallbackIndex = list.indices.randomElement() else { return nil }
        return GameTask(kind: kind, difficulty: difficulty, index: fallbackIndex, text: list[fallbackIndex])
    }
}

/// Deterministically maps each of the 64 tiles to three distinct tasks
/// (one for each difficulty) from the shared TaskBank. The 192 mappings
/// are unique across the bank, so no two tile-level combinations repeat.
final class BoardTaskProvider {
    static let shared = BoardTaskProvider()

    private init() {}

    func kind(forTile tile: Int) -> TaskKind {
        tile % 2 == 0 ? .truth : .dare
    }

    func task(tile: Int, difficulty: Difficulty) -> GameTask? {
        let boundedTile = min(max(tile, 0), BoardLayout.tileCount - 1)
        let kind = kind(forTile: boundedTile)
        let group = boundedTile / 2
        let offset: Int

        switch difficulty {
        case .basic: offset = 0
        case .medium: offset = 40
        case .adult: offset = 2
        }

        let count = TaskBank.shared.count(kind: kind, difficulty: difficulty)
        guard count > 0 else { return nil }
        let index = (group * 3 + offset) % count
        return TaskBank.shared.task(kind: kind, difficulty: difficulty, index: index)
    }
}