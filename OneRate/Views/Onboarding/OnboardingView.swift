import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var context
    @State private var businessName = ""
    @State private var ownerName = ""
    @State private var phone = ""
    @State private var email = ""

    private var trimmedName: String {
        businessName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "lock.fill")
                            .font(.largeTitle)
                            .foregroundStyle(Color.brandOrange)
                        Text("Welcome to OneRate")
                            .font(.title.bold())
                            .foregroundStyle(Color.brandNavy)
                        Text("Estimates and invoices for the trades. Your price never goes up.")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                Section("Your business") {
                    TextField("Business name", text: $businessName)
                        .textContentType(.organizationName)
                    TextField("Your name", text: $ownerName)
                        .textContentType(.name)
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }

                Section {
                    Button("Get started", action: save)
                        .buttonStyle(PrimaryButtonStyle())
                        .disabled(trimmedName.isEmpty)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                } footer: {
                    Text("This shows on every estimate and invoice. You can change it later in Settings.")
                }
            }
            .navigationTitle("Set up")
        }
    }

    private func save() {
        let profile = BusinessProfile(businessName: trimmedName, ownerName: ownerName, phone: phone, email: email)
        context.insert(profile)
    }
}
