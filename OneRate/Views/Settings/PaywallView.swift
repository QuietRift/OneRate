import StoreKit
import SwiftUI

/// Apple's built-in subscription screen with OneRate's message on top.
struct PaywallView: View {
    private let features = [
        "Unlimited estimates and invoices",
        "Unlimited customers",
        "PDF, print and share",
        "Customer signatures",
        "Your price locked for life",
        "Cancel in one tap"
    ]

    var body: some View {
        SubscriptionStoreView(groupID: SubscriptionConfig.groupID) {
            VStack(spacing: 14) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(Color.brandOrange)
                Text("One plan. One rate.")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.brandNavy)
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(features, id: \.self) { feature in
                        Label(feature, systemImage: "checkmark.circle.fill")
                    }
                }
                .foregroundStyle(Color.brandNavy)
                Text("Everything included. No paywalls inside the app.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .storeButton(.visible, for: .restorePurchases)
        .subscriptionStoreButtonLabel(.multiline)
        .tint(Color.brandOrange)
    }
}
