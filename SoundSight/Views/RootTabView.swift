import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ExploreView()
                .tabItem { Label("Explore", systemImage: "chart.xyaxis.line") }
            SonicSettingsView()
                .tabItem { Label("Sound", systemImage: "waveform") }
            AccessibilityStatusView()
                .tabItem { Label("Status", systemImage: "accessibility") }
        }
    }
}
