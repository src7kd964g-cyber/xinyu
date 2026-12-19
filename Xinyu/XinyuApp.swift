import SwiftUI

@main
struct XinyuApp: App {
    @StateObject private var store = CoupleStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if let screen = DemoMode.screen {
                    DemoPreviewRootView(screen: screen)
                } else {
                    HomeView()
                }
            }
            .environmentObject(store)
            .preferredColorScheme(.dark)
            .tint(Palette.pink)
        }
    }
}