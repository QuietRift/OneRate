import Foundation
import SwiftData

/// Named actions that change several things at once ("domain commands").
@MainActor
enum DocumentService {
    static func profile(in context: ModelContext) -> BusinessProfile? {
        try? context.fetch(FetchDescriptor<BusinessProfile>()).first
    }

    /// Creates a numbered draft using the business defaults.
    @discardableResult
    static func create(
        _ kind: DocumentKind,
        for customer: Customer? = nil,
        addStarterLine: Bool = true,
        in context: ModelContext
    ) -> WorkDocument {
        let profile = profile(in: context)
        let document = WorkDocument(
            kind: kind,
            number: profile?.takeNumber(for: kind) ?? 1,
            customer: customer,
            taxRate: profile?.defaultTaxRate ?? 0,
            dueInDays: profile?.defaultDueDays ?? 14
        )
        context.insert(document)
        if addStarterLine {
            document.lineItems.append(LineItem(sortOrder: 0))
        }
        return document
    }

    static func addLine(to document: WorkDocument) {
        let next = (document.lineItems.map(\.sortOrder).max() ?? -1) + 1
        document.lineItems.append(LineItem(sortOrder: next))
    }

    static func delete(_ line: LineItem, from document: WorkDocument, in context: ModelContext) {
        document.lineItems.removeAll { $0.id == line.id }
        context.delete(line)
    }

    /// Copies an estimate into a new invoice. Returns nil if it was already converted.
    @discardableResult
    static func convertToInvoice(_ estimate: WorkDocument, in context: ModelContext) -> WorkDocument? {
        guard estimate.kind == .estimate, estimate.convertedInvoiceNumber == nil else { return nil }

        let invoice = create(.invoice, for: estimate.customer, addStarterLine: false, in: context)
        invoice.title = estimate.title
        invoice.taxRate = estimate.taxRate
        invoice.discount = estimate.discount
        invoice.notes = estimate.notes
        invoice.signatureData = estimate.signatureData
        invoice.convertedFromNumber = estimate.number
        for line in estimate.sortedLineItems {
            invoice.lineItems.append(
                LineItem(detail: line.detail, quantity: line.quantity, unitPrice: line.unitPrice, sortOrder: line.sortOrder)
            )
        }

        estimate.status = .accepted
        estimate.convertedInvoiceNumber = invoice.number
        return invoice
    }

    static func markPaid(_ invoice: WorkDocument) {
        invoice.status = .paid
    }
}
