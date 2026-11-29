import SwiftUI

struct DocumentRow: View {
    let document: WorkDocument

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                Text(document.customer?.name ?? "No customer yet")
                    .font(.headline)
                Text("\(document.displayNumber) · \(document.issueDate.shortDate)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if !document.title.isEmpty {
                    Text(document.title)
                        .font(.subheadline)
                        .lineLimit(1)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(document.totals.total.currency)
                    .font(.headline.monospacedDigit())
                StatusBadge(status: document.status, isOverdue: document.isOverdue)
            }
        }
        .padding(.vertical, 2)
    }
}
