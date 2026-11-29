import SwiftUI

struct StatusBadge: View {
    let status: DocumentStatus
    var isOverdue = false

    var body: some View {
        Text(isOverdue ? "Overdue" : status.rawValue)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }

    private var color: Color {
        if isOverdue { return .red }
        switch status {
        case .draft: return .gray
        case .sent: return .brandNavy
        case .accepted: return .brandOrange
        case .paid: return .green
        }
    }
}
