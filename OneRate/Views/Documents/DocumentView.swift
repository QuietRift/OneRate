import SwiftData
import SwiftUI

/// The estimate/invoice screen. Every field saves as you type.
struct DocumentView: View {
    @Environment(\.modelContext) private var context
    @Bindable var document: WorkDocument
    @Query(sort: \Customer.name) private var customers: [Customer]
    @State private var showingNewCustomer = false

    var body: some View {
        Form {
            DocumentActionsSection(document: document)

            Section("Customer") {
                Picker("Customer", selection: $document.customer) {
                    Text("Choose…").tag(Customer?.none)
                    ForEach(customers) { customer in
                        Text(customer.name).tag(Optional(customer))
                    }
                }
                Button("New customer", systemImage: "person.badge.plus") {
                    showingNewCustomer = true
                }
            }

            Section("Job") {
                TextField("What's the job? (e.g. Water heater install)", text: $document.title, axis: .vertical)
                DatePicker("Date", selection: $document.issueDate, displayedComponents: .date)
                DatePicker(
                    document.kind == .invoice ? "Due" : "Valid until",
                    selection: $document.dueDate,
                    displayedComponents: .date
                )
            }

            Section("Line items") {
                ForEach(document.sortedLineItems) { line in
                    LineItemEditor(line: line)
                }
                .onDelete(perform: deleteLines)
                Button("Add line", systemImage: "plus.circle.fill") {
                    DocumentService.addLine(to: document)
                }
            }

            Section("Discount & tax") {
                LabeledContent("Discount") {
                    DecimalField(placeholder: "0", value: $document.discount)
                        .multilineTextAlignment(.trailing)
                }
                LabeledContent("Tax rate (%)") {
                    DecimalField(placeholder: "0", value: $document.taxRate)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section("Totals") {
                let totals = document.totals
                LabeledContent("Subtotal", value: totals.subtotal.currency)
                if totals.discount > 0 {
                    LabeledContent("Discount", value: "−" + totals.discount.currency)
                }
                LabeledContent("Tax", value: totals.tax.currency)
                LabeledContent {
                    Text(totals.total.currency).bold()
                } label: {
                    Text("Total").bold()
                }
            }

            Section("Notes") {
                TextField("Shows on the PDF (warranty, scope, thank-you)", text: $document.notes, axis: .vertical)
                    .lineLimit(2...6)
            }
        }
        .navigationTitle(document.displayNumber)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .sheet(isPresented: $showingNewCustomer) {
            CustomerEditorView(customer: nil) { newCustomer in
                document.customer = newCustomer
            }
        }
    }

    private func deleteLines(at offsets: IndexSet) {
        let lines = document.sortedLineItems
        for index in offsets {
            DocumentService.delete(lines[index], from: document, in: context)
        }
    }
}
