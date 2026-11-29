import SwiftData
import SwiftUI

struct CustomersView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Customer.name) private var customers: [Customer]
    @State private var search = ""
    @State private var showingNew = false

    private var filtered: [Customer] {
        let term = search.trimmingCharacters(in: .whitespaces)
        guard !term.isEmpty else { return customers }
        return customers.filter {
            $0.name.localizedCaseInsensitiveContains(term) || $0.phone.contains(term)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered) { customer in
                    NavigationLink(value: customer) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(customer.name)
                                .font(.headline)
                            if !customer.phone.isEmpty {
                                Text(customer.phone)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .onDelete(perform: delete)
            }
            .overlay {
                if customers.isEmpty {
                    ContentUnavailableView(
                        "No customers yet",
                        systemImage: "person.2",
                        description: Text("Tap + to add your first customer.")
                    )
                }
            }
            .searchable(text: $search, prompt: "Search customers")
            .navigationTitle("Customers")
            .navigationDestination(for: Customer.self) { customer in
                CustomerDetailView(customer: customer)
            }
            .toolbar {
                Button("New customer", systemImage: "plus") { showingNew = true }
            }
            .sheet(isPresented: $showingNew) {
                CustomerEditorView(customer: nil)
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        let current = filtered
        for index in offsets {
            context.delete(current[index])
        }
    }
}
