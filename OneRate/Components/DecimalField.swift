import SwiftUI

/// A number field for money and quantities. Keeps its own text while you type,
/// so it never loops with SwiftData.
struct DecimalField: View {
    let placeholder: String
    @Binding var value: Decimal
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(.decimalPad)
            .focused($focused)
            .onAppear { text = Self.display(value) }
            .onChange(of: text) { _, newText in
                let cleaned = newText.filter { $0.isNumber || $0 == "." }
                if let parsed = Decimal(string: cleaned) {
                    if parsed != value { value = parsed }
                } else if cleaned.isEmpty, value != 0 {
                    value = 0
                }
            }
            .onChange(of: focused) { _, isFocused in
                if !isFocused { text = Self.display(value) }
            }
    }

    private static func display(_ value: Decimal) -> String {
        value == 0 ? "" : "\(value)"
    }
}
