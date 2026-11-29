import SwiftData
import SwiftUI

/// Status, total and the main actions at the top of a document.
struct DocumentActionsSection: View {
    @Environment(\.modelContext) private var context
    @Bindable var document: WorkDocument
    @Query private var profiles: [BusinessProfile]
    @State private var message: String?
    @State private var pdfFile: PDFFile?
    @State private var showingSignature = false

    var body: some View {
        Section {
            HStack {
                StatusBadge(status: document.status, isOverdue: document.isOverdue)
                Spacer()
                Text(document.totals.total.currency)
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(Color.brandNavy)
            }

            Picker("Status", selection: $document.status) {
                ForEach(document.kind.statuses) { status in
                    Text(status.rawValue).tag(status)
                }
            }

            Button("Preview, Share or Print PDF", systemImage: "doc.richtext", action: makePDF)
                .fontWeight(.semibold)

            Button(
                document.signatureData == nil ? "Get Customer Signature" : "Replace Signature",
                systemImage: "signature"
            ) {
                showingSignature = true
            }

            if document.kind == .estimate {
                if let invoiceNumber = document.convertedInvoiceNumber {
                    Label(
                        "Converted to \(DocumentRules.displayNumber(kind: .invoice, number: invoiceNumber))",
                        systemImage: "checkmark.seal.fill"
                    )
                    .foregroundStyle(.green)
                } else {
                    Button("Convert to Invoice", systemImage: "arrow.right.doc.on.clipboard", action: convert)
                }
            } else if document.status != .paid {
                Button("Mark as Paid", systemImage: "checkmark.circle.fill") {
                    DocumentService.markPaid(document)
                }
            } else if let paidDate = document.paidDate {
                Label("Paid \(paidDate.shortDate)", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        }
        .alert("Invoice created", isPresented: .constant(message != nil)) {
            Button("OK") { message = nil }
        } message: {
            Text(message ?? "")
        }
        .sheet(item: $pdfFile) { file in
            PDFPreviewView(file: file)
        }
        .sheet(isPresented: $showingSignature) {
            SignaturePad { data in
                document.signatureData = data
            }
        }
    }

    private func convert() {
        if let invoice = DocumentService.convertToInvoice(document, in: context) {
            message = "\(invoice.displayNumber) is ready under Invoices with every line copied over."
        }
    }

    private func makePDF() {
        if let url = PDFExporter.makePDF(for: document, profile: profiles.first) {
            pdfFile = PDFFile(url: url, title: document.displayNumber)
        }
    }
}
