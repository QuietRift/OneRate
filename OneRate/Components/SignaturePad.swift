import SwiftUI

/// Sign-on-the-line signature. Fills the sheet in portrait or landscape.
struct SignaturePad: View {
    @Environment(\.dismiss) private var dismiss
    var onSave: (Data) -> Void

    @State private var strokes: [[CGPoint]] = []
    @State private var current: [CGPoint] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("Have your customer sign on the line to approve the work.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                GeometryReader { proxy in
                    ZStack(alignment: .bottomLeading) {
                        signingLine
                        SignatureStrokes(strokes: strokes + [current], color: .primary)
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in current.append(value.location) }
                            .onEnded { _ in
                                strokes.append(current)
                                current = []
                            }
                    )
                    // Rotating mid-signature would misplace the ink, so start fresh.
                    .onChange(of: proxy.size) { _, _ in
                        strokes = []
                        current = []
                    }
                }

                Button("Clear", role: .destructive) {
                    strokes = []
                    current = []
                }
                .disabled(strokes.isEmpty)
            }
            .padding()
            .navigationTitle("Signature")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(strokes.isEmpty)
                }
            }
        }
    }

    /// ✕ ____________
    ///    Signature
    private var signingLine: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .bottom, spacing: 8) {
                Text("✕")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                Rectangle()
                    .fill(Color.secondary)
                    .frame(height: 1)
            }
            Text("Signature")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 30)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .allowsHitTesting(false)
    }

    /// Crops to just the ink, then saves a black-on-clear PNG for the PDF.
    private func save() {
        let points = strokes.flatMap { $0 }
        guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
              let minY = points.map(\.y).min(), let maxY = points.map(\.y).max() else { return }

        let padding: CGFloat = 8
        let origin = CGPoint(x: minX - padding, y: minY - padding)
        let size = CGSize(width: maxX - minX + padding * 2, height: maxY - minY + padding * 2)
        let shifted = strokes.map { stroke in
            stroke.map { CGPoint(x: $0.x - origin.x, y: $0.y - origin.y) }
        }

        let renderer = ImageRenderer(
            content: SignatureStrokes(strokes: shifted, color: .black)
                .frame(width: size.width, height: size.height)
        )
        renderer.scale = 3
        if let png = renderer.uiImage?.pngData() {
            onSave(png)
        }
        dismiss()
    }
}

struct SignatureStrokes: View {
    let strokes: [[CGPoint]]
    var color: Color = .black

    var body: some View {
        Canvas { context, _ in
            for stroke in strokes where stroke.count > 1 {
                var path = Path()
                path.addLines(stroke)
                context.stroke(
                    path,
                    with: .color(color),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                )
            }
        }
    }
}
