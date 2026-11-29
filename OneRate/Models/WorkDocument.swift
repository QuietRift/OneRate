import Foundation
import SwiftData

enum DocumentKind: String, Codable, CaseIterable, Identifiable {
    case estimate = "Estimate"
    case invoice = "Invoice"

    var id: Self { self }
    var plural: String { rawValue + "s" }
    var prefix: String { self == .estimate ? "EST" : "INV" }

    /// The statuses that make sense for this kind of document.
    var statuses: [DocumentStatus] {
        self == .estimate ? [.draft, .sent, .accepted] : [.draft, .sent, .paid]
    }
}

enum DocumentStatus: String, Codable, CaseIterable, Identifiable {
    case draft = "Draft"
    case sent = "Sent"
    case accepted = "Accepted"
    case paid = "Paid"

    var id: Self { self }
}

/// One estimate or one invoice. Both share the same shape, so one model covers both.
@Model
final class WorkDocument {
    @Attribute(.unique) var id: UUID
    var kindRaw: String
    var statusRaw: String
    var number: Int
    var title: String
    var issueDate: Date
    var dueDate: Date
    var taxRate: Decimal
    var discount: Decimal
    var notes: String
    @Attribute(.externalStorage) var signatureData: Data? = nil
    var paidDate: Date? = nil
    var convertedFromNumber: Int? = nil
    var convertedInvoiceNumber: Int? = nil
    var customer: Customer?

    @Relationship(deleteRule: .cascade, inverse: \LineItem.document)
    var lineItems: [LineItem] = []

    init(kind: DocumentKind, number: Int, customer: Customer? = nil, taxRate: Decimal = 0, dueInDays: Int = 14) {
        self.id = UUID()
        self.kindRaw = kind.rawValue
        self.statusRaw = DocumentStatus.draft.rawValue
        self.number = number
        self.title = ""
        self.issueDate = .now
        self.dueDate = Calendar.current.date(byAdding: .day, value: dueInDays, to: .now) ?? .now
        self.taxRate = taxRate
        self.discount = 0
        self.notes = ""
        self.customer = customer
    }

    var kind: DocumentKind {
        get { DocumentKind(rawValue: kindRaw) ?? .estimate }
        set { kindRaw = newValue.rawValue }
    }

    /// Setting Paid stamps the paid date; moving off Paid clears it.
    var status: DocumentStatus {
        get { DocumentStatus(rawValue: statusRaw) ?? .draft }
        set {
            statusRaw = newValue.rawValue
            if newValue == .paid {
                if paidDate == nil { paidDate = .now }
            } else {
                paidDate = nil
            }
        }
    }

    var displayNumber: String {
        DocumentRules.displayNumber(kind: kind, number: number)
    }

    var sortedLineItems: [LineItem] {
        lineItems.sorted { $0.sortOrder < $1.sortOrder }
    }

    var totals: DocumentTotals {
        DocumentRules.totals(
            lines: lineItems.map { (quantity: $0.quantity, unitPrice: $0.unitPrice) },
            discount: discount,
            taxRate: taxRate
        )
    }

    var isOverdue: Bool {
        DocumentRules.isOverdue(status: status, kind: kind, dueDate: dueDate)
    }
}
