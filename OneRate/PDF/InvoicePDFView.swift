import SwiftUI
import UIKit

/// A US Letter page (612 × 792 points) drawn with SwiftUI, then turned into a PDF.
struct InvoicePDFView: View {
    let document: WorkDocument
    let profile: BusinessProfile?

    static let pageSize = CGSize(width: 612, height: 792)

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            header
            Divider()
            billTo
            lineTable
            totalsBlock
            footerNotes
            Spacer(minLength: 0)
            Text("Made with OneRate")
                .font(.system(size: 8))
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity)
        }
        .padding(40)
        .frame(width: Self.pageSize.width, height: Self.pageSize.height, alignment: .top)
        .background(Color.white)
        .foregroundStyle(Color.black)
        .font(.system(size: 10))
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            if let data = profile?.logoData, let logo = UIImage(data: data) {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 64, height: 64)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(profile?.businessName ?? "Your Business")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.brandNavy)
                if let profile {
                    ForEach([profile.ownerName, profile.phone, profile.email, profile.address].filter { !$0.isEmpty }, id: \.self) {
                        Text($0)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(document.kind.rawValue.uppercased())
                    .font(.system(size: 26, weight: .heavy))
                    .foregroundStyle(Color.brandNavy)
                Text(document.displayNumber)
                    .font(.system(size: 11, weight: .semibold))
                Text("Date: \(document.issueDate.shortDate)")
                Text("\(document.kind == .invoice ? "Due" : "Valid until"): \(document.dueDate.shortDate)")
                if let from = document.convertedFromNumber {
                    Text("From estimate \(DocumentRules.displayNumber(kind: .estimate, number: from))")
                        .foregroundStyle(.gray)
                }
            }
        }
    }

    private var billTo: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(document.kind == .invoice ? "BILL TO" : "PREPARED FOR")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.brandOrange)
                if let customer = document.customer {
                    Text(customer.name).font(.system(size: 11, weight: .semibold))
                    ForEach([customer.address, customer.phone, customer.email].filter { !$0.isEmpty }, id: \.self) {
                        Text($0)
                    }
                }
            }
            Spacer()
            if !document.title.isEmpty {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("JOB")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.brandOrange)
                    Text(document.title)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 220, alignment: .trailing)
                }
            }
        }
    }

    private var lineTable: some View {
        VStack(spacing: 0) {
            HStack {
                Text("DESCRIPTION").frame(maxWidth: .infinity, alignment: .leading)
                Text("QTY").frame(width: 50, alignment: .trailing)
                Text("PRICE").frame(width: 80, alignment: .trailing)
                Text("AMOUNT").frame(width: 90, alignment: .trailing)
            }
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(.white)
            .padding(8)
            .background(Color.brandNavy)

            ForEach(document.sortedLineItems) { line in
                HStack(alignment: .top) {
                    Text(line.detail.isEmpty ? "—" : line.detail).frame(maxWidth: .infinity, alignment: .leading)
                    Text(line.quantity.formatted()).frame(width: 50, alignment: .trailing)
                    Text(line.unitPrice.currency).frame(width: 80, alignment: .trailing)
                    Text(line.amount.currency).frame(width: 90, alignment: .trailing)
                }
                .padding(8)
                Divider()
            }
        }
    }

    private var totalsBlock: some View {
        let totals = document.totals
        return VStack(alignment: .trailing, spacing: 4) {
            totalRow("Subtotal", totals.subtotal.currency)
            if totals.discount > 0 {
                totalRow("Discount", "−" + totals.discount.currency)
            }
            totalRow("Tax (\(document.taxRate.formatted())%)", totals.tax.currency)
            totalRow("TOTAL", totals.total.currency, bold: true)
            if document.status == .paid, let paid = document.paidDate {
                Text("PAID \(paid.shortDate)")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(.green)
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func totalRow(_ label: String, _ value: String, bold: Bool = false) -> some View {
        HStack {
            Text(label)
            Text(value).frame(width: 100, alignment: .trailing)
        }
        .font(.system(size: bold ? 13 : 10, weight: bold ? .bold : .regular))
        .foregroundStyle(bold ? Color.brandNavy : Color.black)
    }

    private var footerNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !document.notes.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("NOTES").font(.system(size: 9, weight: .bold)).foregroundStyle(Color.brandOrange)
                    Text(document.notes)
                }
            }
            if document.kind == .invoice, let instructions = profile?.paymentInstructions, !instructions.isEmpty {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PAYMENT").font(.system(size: 9, weight: .bold)).foregroundStyle(Color.brandOrange)
                    Text(instructions)
                }
            }
            if let data = document.signatureData, let signature = UIImage(data: data) {
                VStack(alignment: .leading, spacing: 2) {
                    Image(uiImage: signature)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 50)
                    Rectangle().frame(width: 200, height: 0.5)
                    Text("Customer approval").foregroundStyle(.gray)
                }
            }
        }
    }
}
