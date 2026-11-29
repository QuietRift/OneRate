import SwiftUI

extension Color {
    /// OneRate navy #14213D
    static let brandNavy = Color(red: 20 / 255, green: 33 / 255, blue: 61 / 255)
    /// OneRate safety orange #F77F00
    static let brandOrange = Color(red: 247 / 255, green: 127 / 255, blue: 0 / 255)
}

/// The big orange button used for the main action on a screen.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.brandOrange.opacity(configuration.isPressed ? 0.8 : 1))
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .opacity(isEnabled ? 1 : 0.4)
    }
}
