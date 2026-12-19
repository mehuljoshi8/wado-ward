import SwiftUI

@main
struct WadoWardApp: App {
    @StateObject private var store = ClosetStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.userName == nil {
                    SignInView()
                } else {
                    MainTabView()
                }
            }
            .environmentObject(store)
            .tint(Theme.green)
        }
    }
}
