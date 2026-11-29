import StoreKit
import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        TabView {
            DocumentsView()
                .tabItem { Label("Jobs", systemImage: "doc.text") }
            CustomersView()
                .tabItem { Label("Customers", systemImage: "person.2") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .tint(Color.brandOrange)
        .subscriptionStatusTask(for: SubscriptionConfig.groupID) { taskState in
            let statuses = taskState.value ?? []
            let active = statuses.contains { status in
                status.state == .subscribed || status.state == .inGracePeriod || status.state == .inBillingRetryPeriod
            }
            await MainActor.run {
                appState.isPro = active
                appState.hasCheckedSubscription = true
            }
        }
    }
}
