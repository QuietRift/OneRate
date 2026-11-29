import SwiftData
import SwiftUI

@main
struct OneRateApp: App {
    @State private var appState = AppState()

    let container: ModelContainer = {
        do {
            return try ModelContainer(for: BusinessProfile.self, Customer.self, WorkDocument.self, LineItem.self)
        } catch {
            fatalError("Could not create OneRate's data store: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(container)
        .environment(appState)
    }
}
