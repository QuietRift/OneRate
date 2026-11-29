import SwiftData
import SwiftUI

/// Home screen: estimates or invoices, newest first.
struct DocumentsView: View {
    @Environment(\.modelContext) private var context
    @Environment(AppState.self) private var appState
    @Query(sort: \WorkDocument.issueDate, order: .reverse) private var documents: [WorkDocument]
    @AppStorage("documentsKind") private var kind: DocumentKind = .estimate
    @State private var path: [WorkDocument] = []
    @State private var showingPaywall = false

    private var visible: [WorkDocument] {
        documents.filter { $0.kind == kind }
    }

    private var unpaidTotal: Decimal {
        documents
            .filter { $0.kind == .invoice && $0.status == .sent }
            .reduce(Decimal(0)) { $0 + $1.totals.total }
    }

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Picker("Show", selection: $kind) {
                    ForEach(DocumentKind.allCases) { option in
                        Text(option.plural).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                if kind == .invoice && unpaidTotal > 0 {
                    LabeledContent("Waiting to be paid", value: unpaidTotal.currency)
                        .fontWeight(.semibold)
                }

                ForEach(visible) { document in
                    NavigationLink(value: document) {
                        DocumentRow(document: document)
                    }
                }
                .onDelete(perform: delete)
            }
            .overlay {
                if visible.isEmpty {
                    ContentUnavailableView(
                        "No \(kind.plural.lowercased()) yet",
                        systemImage: "doc.text",
                        description: Text("Tap + to start one.")
                    )
                }
            }
            .navigationTitle("OneRate")
            .navigationDestination(for: WorkDocument.self) { document in
                DocumentView(document: document)
            }
            .toolbar {
                Menu {
                    Button("New Estimate", systemImage: "doc.badge.plus") { startNew(.estimate) }
                    Button("New Invoice", systemImage: "dollarsign.circle") { startNew(.invoice) }
                } label: {
                    Label("New", systemImage: "plus")
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .onChange(of: appState.isPro) { _, isPro in
                if isPro { showingPaywall = false }
            }
        }
    }

    private func startNew(_ newKind: DocumentKind) {
        guard appState.isPro else {
            showingPaywall = true
            return
        }
        kind = newKind
        let document = DocumentService.create(newKind, in: context)
        path.append(document)
    }

    private func delete(at offsets: IndexSet) {
        let current = visible
        for index in offsets {
            context.delete(current[index])
        }
    }
}
