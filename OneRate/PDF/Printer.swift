import UIKit

@MainActor
enum Printer {
    /// Opens the system print sheet (AirPrint) for a PDF file.
    static func printPDF(at url: URL, jobName: String) {
        let info = UIPrintInfo(dictionary: nil)
        info.outputType = .general
        info.jobName = jobName

        let controller = UIPrintInteractionController.shared
        controller.printInfo = info
        controller.printingItem = url
        controller.present(animated: true)
    }
}
