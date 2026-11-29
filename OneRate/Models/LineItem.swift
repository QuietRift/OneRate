import Foundation
import SwiftData

/// One line on an estimate or invoice: labor, a part, materials.
@Model
final class LineItem {
    @Attribute(.unique) var id: UUID
    var detail: String
    var quantity: Decimal
    var unitPrice: Decimal
    var sortOrder: Int
    var document: WorkDocument?

    init(detail: String = "", quantity: Decimal = 1, unitPrice: Decimal = 0, sortOrder: Int = 0) {
        self.id = UUID()
        self.detail = detail
        self.quantity = quantity
        self.unitPrice = unitPrice
        self.sortOrder = sortOrder
    }

    var amount: Decimal {
        DocumentRules.lineAmount(quantity: quantity, unitPrice: unitPrice)
    }
}
