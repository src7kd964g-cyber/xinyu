import SwiftUI
import UIKit

struct CoupleEntryFlow: View {
    let route: GameRoute

    @EnvironmentObject private var store: CoupleStore
    @Environment(\.dismiss) private var dismiss
    @State private var entered = false

    var body: some View {
        ZStack {
            if entered {
                Group {
                    switch route {
                    case .truthDare:
                        TruthDareView(onExit: { dismiss() })
                    case .board:
                        BoardGameView(onExit: { dismiss() })
                    }
                }
                .transition(
                    .asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .opacity
                    )
                )
            } else {
                CoupleSetupView(
                    route: route,
                    onCancel: { dismiss() },
                    onConfirm: { male, female in
                        store.saveNames(male: male, female: female)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        withAnimation(.spring(response: 0.48, dampingFraction: 0.86)) {
                            entered = true
                        }
                    }
                )
                .transition(
                    .asymmetric(
                        insertion: .move(edge: .leading).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    )
                )
            }
        }
        .preferredColorScheme(.dark)
    }
}