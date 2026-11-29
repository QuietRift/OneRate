import SwiftData
import SwiftUI

/// First launch shows setup. After that, the main tabs.
struct RootView: View {
    @Query private var profiles: [BusinessProfile]

    var body: some View {
        if profiles.isEmpty {
            OnboardingView()
        } else {
            MainTabView()
        }
    }
}
