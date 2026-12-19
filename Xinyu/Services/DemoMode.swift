import Foundation

// MARK: - Simulator preview mode
// Activated only when the app is launched with `-demoScreen <screen>`
// (used by the GitHub Actions screenshot job). Normal launches are unaffected.

enum DemoScreen: String {
    case home
    case settings
    case setupTruth = "setup_truth"
    case setupBoard = "setup_board"
    case truthBasic = "truth_basic"
    case truthMedium = "truth_medium"
    case truthAdult = "truth_adult"
    case dareMedium = "dare_medium"
    case board
    case boardPreview = "board_preview"
    case boardTask = "board_task"
    case boardAdult = "board_adult"
    case adultGate = "adult_gate"
    case winner
}

enum TruthDemoPreset {
    case truthBasic
    case truthMedium
    case truthAdult
    case dareMedium
}

enum BoardDemoPreset {
    case midgame
    case preview(tile: Int)
    case landed(tile: Int, initialDifficulty: Difficulty)
    case winner(player: Int)
}

enum DemoMode {
    static var screen: DemoScreen? {
        guard let raw = UserDefaults.standard.string(forKey: "demoScreen") else { return nil }
        return DemoScreen(rawValue: raw)
    }

    static var isActive: Bool {
        screen != nil
    }
}