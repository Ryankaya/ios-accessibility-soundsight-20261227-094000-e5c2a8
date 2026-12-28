import SwiftUI

@main
struct SoundSightApp: App {
    @StateObject private var exploreVM = ExploreViewModel()
    @StateObject private var a11yVM = AccessibilityViewModel()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(exploreVM)
                .environmentObject(a11yVM)
        }
    }
}
