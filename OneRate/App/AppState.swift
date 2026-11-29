import Foundation
import Observation

enum SubscriptionConfig {
    /// The Subscription Group ID from OneRate.storekit (group "One Rate Pro").
    static let groupID = "1F28295E"
}

/// App-wide state that isn't stored in SwiftData.
@Observable
@MainActor
final class AppState {
    var isPro = false
    var hasCheckedSubscription = false
}
