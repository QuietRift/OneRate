import SwiftUI

struct LineItemEditor: View {
    @Bindable var line: LineItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Labor, part or material", text: $line.detail, axis: .vertical)
                .font(.body.weight(.medium))
            HStack {
                DecimalField(placeholder: "Qty", value: $line.quantity)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 64)
                Text("×")
                    .foregroundStyle(.secondary)
                DecimalField(placeholder: "Price", value: $line.unitPrice)
                    .textFieldStyle(.roundedBorder)
                Spacer()
                Text(line.amount.currency)
                    .font(.body.monospacedDigit())
                    .foregroundStyle(Color.brandNavy)
            }
        }
        .padding(.vertical, 4)
    }
}
