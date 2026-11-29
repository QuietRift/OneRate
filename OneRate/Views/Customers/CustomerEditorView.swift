import SwiftData
import SwiftUI

/// Creates a customer (customer == nil) or edits one. Changes save only when you tap Save.
struct CustomerEditorView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let customer: Customer?
    var onSave: ((Customer) -> Void)? = nil

    @State private var name = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var address = ""
    @State private var notes = ""
    @State private var loaded = false

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Customer") {
                    TextField("Name", text: $name)
                        .textContentType(.name)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
                Section("Job address") {
                    TextField("Street, city", text: $address, axis: .vertical)
                        .lineLimit(2...4)
                }
                Section("Notes") {
                    TextField("Gate code, dog, best time to call…", text: $notes, axis: .vertical)
                        .lineLimit(2...6)
                }
            }
            .navigationTitle(customer == nil ? "New Customer" : "Edit Customer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded, let customer else { return }
        loaded = true
        name = customer.name
        phone = customer.phone
        email = customer.email
        address = customer.address
        notes = customer.notes
    }

    private func save() {
        let target: Customer
        if let customer {
            target = customer
        } else {
            target = Customer(name: trimmedName)
            context.insert(target)
        }
        target.name = trimmedName
        target.phone = phone
        target.email = email
        target.address = address
        target.notes = notes
        onSave?(target)
        dismiss()
    }
}
