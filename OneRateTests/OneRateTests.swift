import Foundation
import SwiftData
import Testing
@testable import OneRate

/// Exact money values. Never write 89.99 as a Double in money tests.
private func d(_ text: String) -> Decimal {
    Decimal(string: text)!
}

struct DocumentRulesTests {
    @Test func totalsApplyDiscountBeforeTax() {
        let totals = DocumentRules.totals(
            lines: [(quantity: 2, unitPrice: d("150")), (quantity: 1, unitPrice: d("89.99"))],
            discount: 20,
            taxRate: 6
        )
        #expect(totals.subtotal == d("389.99"))
        #expect(totals.discount == 20)
        #expect(totals.tax == d("22.20"))
        #expect(totals.total == d("392.19"))
    }

    @Test func discountNeverMakesTotalNegative() {
        let totals = DocumentRules.totals(lines: [(quantity: 1, unitPrice: 50)], discount: 80, taxRate: 10)
        #expect(totals.discount == 50)
        #expect(totals.total == 0)
    }

    @Test func numbersArePadded() {
        #expect(DocumentRules.displayNumber(kind: .invoice, number: 7) == "INV-0007")
        #expect(DocumentRules.displayNumber(kind: .estimate, number: 1234) == "EST-1234")
    }

    @Test func onlyUnpaidInvoicesGoOverdue() {
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: .now)!
        #expect(DocumentRules.isOverdue(status: .sent, kind: .invoice, dueDate: lastWeek))
        #expect(!DocumentRules.isOverdue(status: .paid, kind: .invoice, dueDate: lastWeek))
        #expect(!DocumentRules.isOverdue(status: .sent, kind: .estimate, dueDate: lastWeek))
    }
}

@MainActor
struct DocumentServiceTests {
    let container: ModelContainer
    let context: ModelContext

    init() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: BusinessProfile.self, Customer.self, WorkDocument.self, LineItem.self,
            configurations: configuration
        )
        context = container.mainContext
        context.insert(BusinessProfile(businessName: "Test Plumbing"))
    }

    @Test func numbersCountUpSeparatelyPerKind() {
        let first = DocumentService.create(.estimate, in: context)
        let second = DocumentService.create(.estimate, in: context)
        let invoice = DocumentService.create(.invoice, in: context)
        #expect(first.number == 1)
        #expect(second.number == 2)
        #expect(invoice.number == 1)
    }

    @Test func convertingCopiesLinesAndLinksBothNumbers() throws {
        let estimate = DocumentService.create(.estimate, in: context)
        let firstLine = try #require(estimate.lineItems.first)
        firstLine.detail = "Labor"
        firstLine.quantity = 3
        firstLine.unitPrice = 95
        DocumentService.addLine(to: estimate)
        estimate.sortedLineItems[1].detail = "Water heater"
        estimate.sortedLineItems[1].unitPrice = d("749.00")
        estimate.taxRate = 6

        let invoice = try #require(DocumentService.convertToInvoice(estimate, in: context))

        #expect(invoice.kind == .invoice)
        #expect(invoice.lineItems.count == 2)
        #expect(invoice.totals == estimate.totals)
        #expect(invoice.convertedFromNumber == estimate.number)
        #expect(estimate.convertedInvoiceNumber == invoice.number)
        #expect(estimate.status == .accepted)
        #expect(DocumentService.convertToInvoice(estimate, in: context) == nil)
    }

    @Test func markingPaidStampsTheDateAndUndoClearsIt() {
        let invoice = DocumentService.create(.invoice, in: context)
        DocumentService.markPaid(invoice)
        #expect(invoice.status == .paid)
        #expect(invoice.paidDate != nil)
        invoice.status = .sent
        #expect(invoice.paidDate == nil)
    }
}
