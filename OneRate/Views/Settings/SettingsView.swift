import StoreKit
import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(AppState.self) private var appState
    @Query private var profiles: [BusinessProfile]
    @State private var showingManage = false
    @State private var showingPaywall = false

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Your plan") {
                    if appState.isPro {
                        Label("OneRate Pro is active", systemImage: "lock.fill")
                            .foregroundStyle(Color.brandNavy)
                        Text("Your price is locked. It won't go up while you stay subscribed.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("Manage or cancel subscription") { showingManage = true }
                    } else {
                        Button("See OneRate Pro") { showingPaywall = true }
                            .fontWeight(.semibold)
                    }
                }

                if let profile = profiles.first {
                    BusinessProfileSections(profile: profile)
                }

                Section("About") {
                    LabeledContent("Version", value: version)
                }
            }
            .navigationTitle("Settings")
            .manageSubscriptionsSheet(isPresented: $showingManage)
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .onChange(of: appState.isPro) { _, isPro in
                if isPro { showingPaywall = false }
            }
        }
    }
}
