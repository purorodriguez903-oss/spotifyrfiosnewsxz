import SwiftUI

@main
struct DenzelXitApp: App {
    @StateObject private var store = DenzelStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.isAuthenticated {
                    RootTabView()
                        .environmentObject(store)
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else {
                    LoginView()
                        .environmentObject(store)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: store.isAuthenticated)
            .preferredColorScheme(store.darkNeonTheme ? .dark : .light)
        }
    }
}
