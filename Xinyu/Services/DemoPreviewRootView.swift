import SwiftUI

/// Root view used only by the automated simulator screenshot job.
/// It embeds the real production views with deterministic sample states.
struct DemoPreviewRootView: View {
    let screen: DemoScreen

    var body: some View {
        Group {
            switch screen {
            case .home:
                HomeView()
            case .settings:
                SettingsSheetView()
            case .setupTruth:
                CoupleEntryFlow(route: .truthDare)
            case .setupBoard:
                CoupleEntryFlow(route: .board)
            case .truthBasic:
                TruthDareView(onExit: {}, demoPreset: .truthBasic)
            case .truthMedium:
                TruthDareView(onExit: {}, demoPreset: .truthMedium)
            case .truthAdult:
                TruthDareView(onExit: {}, demoPreset: .truthAdult)
            case .dareMedium:
                TruthDareView(onExit: {}, demoPreset: .dareMedium)
            case .board:
                BoardGameView(onExit: {}, demoPreset: .midgame)
            case .boardPreview:
                BoardGameView(onExit: {}, demoPreset: .preview(tile: 24))
            case .boardTask:
                BoardGameView(onExit: {}, demoPreset: .landed(tile: 30, initialDifficulty: .basic))
            case .boardAdult:
                BoardGameView(onExit: {}, demoPreset: .landed(tile: 21, initialDifficulty: .adult))
            case .adultGate:
                AdultGateView(onAccept: {}, onCancel: {})
            case .winner:
                BoardGameView(onExit: {}, demoPreset: .winner(player: 0))
            }
        }
    }
}