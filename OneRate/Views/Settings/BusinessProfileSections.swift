import PhotosUI
import SwiftUI

/// Business info, logo and defaults. Edits save as you type.
struct BusinessProfileSections: View {
    @Bindable var profile: BusinessProfile
    @State private var logoItem: PhotosPickerItem?

    var body: some View {
        Section("Business") {
            TextField("Business name", text: $profile.businessName)
            TextField("Your name", text: $profile.ownerName)
            TextField("Phone", text: $profile.phone)
                .keyboardType(.phonePad)
            TextField("Email", text: $profile.email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
            TextField("Business address", text: $profile.address, axis: .vertical)
                .lineLimit(1...3)
        }

        Section("Logo") {
            HStack {
                if let data = profile.logoData, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 56)
                } else {
                    Image(systemName: "photo")
                        .font(.title)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                PhotosPicker(selection: $logoItem, matching: .images) {
                    Text(profile.logoData == nil ? "Add logo" : "Change")
                }
            }
            if profile.logoData != nil {
                Button("Remove logo", role: .destructive) {
                    profile.logoData = nil
                }
            }
        }
        .onChange(of: logoItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self) {
                    profile.logoData = data
                }
            }
        }

        Section {
            LabeledContent("Tax rate (%)") {
                DecimalField(placeholder: "0", value: $profile.defaultTaxRate)
                    .multilineTextAlignment(.trailing)
            }
            Stepper("Due in \(profile.defaultDueDays) days", value: $profile.defaultDueDays, in: 0...90)
        } header: {
            Text("Defaults for new documents")
        } footer: {
            Text("Next numbers: EST-\(String(format: "%04d", profile.nextEstimateNumber)) and INV-\(String(format: "%04d", profile.nextInvoiceNumber)).")
        }

        Section("Payment instructions on invoices") {
            TextField("e.g. Cash, check or Zelle to 313-555-0100", text: $profile.paymentInstructions, axis: .vertical)
                .lineLimit(2...5)
        }
    }
}
