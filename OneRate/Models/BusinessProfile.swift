import Foundation
import SwiftData

/// The user's own business. There is only ever one.
@Model
final class BusinessProfile {
    var businessName: String
    var ownerName: String
    var phone: String
    var email: String
    var address: String
    var paymentInstructions: String
    @Attribute(.externalStorage) var logoData: Data? = nil
    var defaultTaxRate: Decimal
    var defaultDueDays: Int
    var nextEstimateNumber: Int
    var nextInvoiceNumber: Int

    init(businessName: String, ownerName: String = "", phone: String = "", email: String = "") {
        self.businessName = businessName
        self.ownerName = ownerName
        self.phone = phone
        self.email = email
        self.address = ""
        self.paymentInstructions = "Payment is due by the date above. Thank you for your business!"
        self.defaultTaxRate = 0
        self.defaultDueDays = 14
        self.nextEstimateNumber = 1
        self.nextInvoiceNumber = 1
    }

    /// Hands out the next number for a kind of document and moves the counter forward.
    func takeNumber(for kind: DocumentKind) -> Int {
        switch kind {
        case .estimate:
            defer { nextEstimateNumber += 1 }
            return nextEstimateNumber
        case .invoice:
            defer { nextInvoiceNumber += 1 }
            return nextInvoiceNumber
        }
    }
}
