import Foundation

struct DocumentTotals: Equatable {
    let subtotal: Decimal
    let discount: Decimal
    let tax: Decimal
    let total: Decimal
}

/// Pure money and numbering rules. No SwiftUI, no SwiftData — easy to test.
enum DocumentRules {
    /// Rounds to cents, half up (2.345 → 2.35).
    static func rounded(_ value: Decimal) -> Decimal {
        var input = value
        var result = Decimal()
        NSDecimalRound(&result, &input, 2, .plain)
        return result
    }

    static func lineAmount(quantity: Decimal, unitPrice: Decimal) -> Decimal {
        rounded(quantity * unitPrice)
    }

    /// Subtotal → minus discount (never below zero) → plus tax on what's left.
    static func totals(
        lines: [(quantity: Decimal, unitPrice: Decimal)],
        discount: Decimal,
        taxRate: Decimal
    ) -> DocumentTotals {
        let subtotal = lines.reduce(Decimal(0)) { sum, line in
            sum + lineAmount(quantity: line.quantity, unitPrice: line.unitPrice)
        }
        let appliedDiscount = min(max(discount, 0), subtotal)
        let taxable = subtotal - appliedDiscount
        let tax = rounded(taxable * max(taxRate, 0) / 100)
        return DocumentTotals(subtotal: subtotal, discount: appliedDiscount, tax: tax, total: taxable + tax)
    }

    /// (.invoice, 7) → "INV-0007"
    static func displayNumber(kind: DocumentKind, number: Int) -> String {
        "\(kind.prefix)-" + String(format: "%04d", number)
    }

    /// Only unpaid invoices can be overdue, and only after their due day has passed.
    static func isOverdue(status: DocumentStatus, kind: DocumentKind, dueDate: Date, now: Date = .now) -> Bool {
        kind == .invoice && status != .paid && dueDate < Calendar.current.startOfDay(for: now)
    }
}
