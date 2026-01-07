import SwiftUI
import CoreData

struct PromptManagerView: View {
    @EnvironmentObject var store: PromptStore
    @Environment(\.managedObjectContext) private var context

    @State private var selectedID: UUID?
    @State private var formResetKey: UUID = UUID()
    
    private var selection: Prompt? {
        guard let id = selectedID else { return nil }
        return store.prompts.first { $0.id == id }
    }
    @State private var showDeleteConfirm: Bool = false

    var body: some View {
        NavigationView {
            List(selection: $selectedID) {
                ForEach(store.prompts, id: \.id) { prompt in
                    VStack(alignment: .leading) {
                        Text(prompt.name).font(.headline)
                        Text(prompt.content).font(.caption).foregroundColor(.secondary).lineLimit(2)
                    }
                    .tag(prompt.id)
                }
                .onMove { source, destination in
                    store.move(from: source, to: destination)
                }
            }
            .accessibilityIdentifier("promptList")
            .frame(minWidth: 280)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    TextField("Buscar", text: Binding(get: { store.searchText }, set: { store.setSearch($0) }))
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 220)
                        .accessibilityIdentifier("searchField")
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(action: { selectedID = nil }) { Label("Nuevo", systemImage: "plus") }
                        .accessibilityIdentifier("newButton")
                }
            }

            Group {
                if let prompt = selection {
                    PromptFormView(title: "Editar Prompt", name: prompt.name, content: prompt.content, onConfirm: { name, content in
                        store.update(prompt, name: name, content: content)
                        selectedID = nil
                    }, onDelete: {
                        showDeleteConfirm = true
                    })
                    .id(prompt.id)
                    .alert(isPresented: $showDeleteConfirm) {
                        Alert(title: Text("Eliminar"), message: Text("¿Eliminar este prompt?"), primaryButton: .destructive(Text("Eliminar")) {
                            store.delete(prompt)
                            selectedID = nil
                        }, secondaryButton: .cancel())
                    }
                } else {
                    PromptFormView(title: "Nuevo Prompt", name: "", content: "", onConfirm: { name, content in
                        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !content.isEmpty else { return }
                        store.create(name: name, content: content)
                        formResetKey = UUID()
                    })
                    .id(formResetKey)
                }
            }
            .frame(minWidth: 520)
        }
    }
}

struct PromptFormView: View {
    let title: String
    @State var name: String
    @State var content: String
    var onConfirm: (String, String) -> Void
    var onDelete: (() -> Void)? = nil

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !content.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.title2).bold()
            TextField("Nombre (máx 50)", text: $name)
                .accessibilityIdentifier("nameField")
            TextEditor(text: $content)
                .frame(minHeight: 240)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.2)))
                .accessibilityIdentifier("contentEditor")
            HStack {
                if let onDelete = onDelete {
                    Button(role: .destructive) { onDelete() } label: { Label("Eliminar", systemImage: "trash") }
                }
                Spacer()
                Button { onConfirm(name, content) } label: { Label("Guardar", systemImage: "checkmark") }
                    .disabled(!isValid)
            }
        }
        .accessibilityIdentifier("formView")
        .textFieldStyle(.roundedBorder)
        .accessibilityElement(children: .contain)
        .padding()
    }
}
