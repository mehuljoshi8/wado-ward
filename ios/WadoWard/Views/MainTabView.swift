import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            ClosetView()
                .tabItem { Label("Closet", systemImage: "hanger") }
            MannequinView()
                .tabItem { Label("Mannequin", systemImage: "figure.stand") }
        }
    }
}
