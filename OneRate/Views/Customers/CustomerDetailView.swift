import SwiftUI

struct CustomerDetailView: View {
    let customer: Customer
    @State private var editing = false

    private var documents: [WorkDocument] {
        customer.documents.sorted { $0.issueDate > $1.issueDate }
    }

    var body: some View {
        List {
            ContactSection(customer: customer)
            if !customer.notes.isEmpty {
                Section("Notes") {
                    Text(customer.notes)
                }
            }
            Section("Estimates & invoices") {
                if documents.isEmpty {
                    Text("Nothing yet. Start one from the Jobs tab.")
                        .foregroundStyle(.secondary)
                }
                ForEach(documents) { document in
                    NavigationLink {
                        DocumentView(document: document)
                    } label: {
                        DocumentRow(document: document)
                    }
                }
            }
        }
        .navigationTitle(customer.name)
        .toolbar {
            Button("Edit") { editing = true }
        }
        .sheet(isPresented: $editing) {
            CustomerEditorView(customer: customer)
        }
    }
}

/// Tap to call, text, email or open the job address in Maps.
struct ContactSection: View {
    let customer: Customer

    var body: some View {
        Section("Contact") {
            if !customer.phone.isEmpty {
                let digits = customer.phone.filter { $0.isNumber || $0 == "+" }
                if let call = URL(string: "tel:\(digits)") {
                    Link(destination: call) { Label(customer.phone, systemImage: "phone.fill") }
                }
                if let text = URL(string: "sms:\(digits)") {
                    Link(destination: text) { Label("Text", systemImage: "message.fill") }
                }
            }
            if !customer.email.isEmpty, let mail = URL(string: "mailto:\(customer.email)") {
                Link(destination: mail) { Label(customer.email, systemImage: "envelope.fill") }
            }
            if !customer.address.isEmpty,
               let query = customer.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
               let maps = URL(string: "https://maps.apple.com/?q=\(query)") {
                Link(destination: maps) { Label(customer.address, systemImage: "map.fill") }
            }
            if customer.phone.isEmpty && customer.email.isEmpty && customer.address.isEmpty {
                Text("No contact details yet. Tap Edit to add them.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
