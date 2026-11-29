import Foundation
import SwiftData

@Model
final class Customer {
    @Attribute(.unique) var id: UUID
    var name: String
    var phone: String
    var email: String
    var address: String
    var notes: String
    var createdAt: Date

    /// Deleting a customer keeps their documents; the documents just lose the link.
    @Relationship(deleteRule: .nullify, inverse: \WorkDocument.customer)
    var documents: [WorkDocument] = []

    init(name: String, phone: String = "", email: String = "", address: String = "", notes: String = "") {
        self.id = UUID()
        self.name = name
        self.phone = phone
        self.email = email
        self.address = address
        self.notes = notes
        self.createdAt = .now
    }
}
