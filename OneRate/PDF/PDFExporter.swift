import SwiftUI

/// A PDF on disk that a sheet can show. URL alone isn't Identifiable, so we wrap it.
struct PDFFile: Identifiable {
    let id = UUID()
    let url: URL
    let title: String
}

@MainActor
enum PDFExporter {
    /// Renders one Letter page to a temporary PDF file and returns its URL.
    static func makePDF(for document: WorkDocument, profile: BusinessProfile?) -> URL? {
        let page = InvoicePDFView(document: document, profile: profile)
            .environment(\.colorScheme, .light)
        let renderer = ImageRenderer(content: page)
        renderer.proposedSize = ProposedViewSize(InvoicePDFView.pageSize)

        let customer = document.customer?.name.replacingOccurrences(of: "/", with: "-") ?? "Customer"
        let url = URL.temporaryDirectory.appending(path: "\(document.displayNumber) \(customer).pdf")
        var mediaBox = CGRect(origin: .zero, size: InvoicePDFView.pageSize)
        guard let pdf = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else { return nil }

        renderer.render { _, draw in
            pdf.beginPDFPage(nil)
            draw(pdf)
            pdf.endPDFPage()
        }
        pdf.closePDF()
        return url
    }
}
