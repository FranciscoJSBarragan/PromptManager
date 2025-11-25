import SwiftUI
import AppKit

struct MenuContentView: View {
    @EnvironmentObject var store: PromptStore
    @State private var copiedPromptID: UUID? = nil

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                TextField("Buscar...", text: Binding(
                    get: { store.searchText },
                    set: { store.setSearch($0) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding(.horizontal, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(store.prompts, id: \.id) { prompt in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(prompt.name)
                                    .font(.headline)
                                Text(prompt.content)
                                    .font(.caption)
                                    .lineLimit(2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button("Copiar") { copyToClipboard(prompt) }
                        }
                        .padding(6)
                        .background(RoundedRectangle(cornerRadius: 6).fill(Color(NSColor.separatorColor)).opacity(0.08))
                    }
                }
                .padding(.horizontal, 8)
            }

            HStack {
                Button("Gestionar Prompts...") { WindowHelper.openManagerWindow() }
                Spacer()
                if let _ = copiedPromptID {
                    Text("¡Copiado!")
                        .font(.caption)
                        .foregroundColor(.green)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
        .frame(width: 300, height: 360)
    }

    private func copyToClipboard(_ prompt: Prompt) {
        let pb = NSPasteboard.general
        pb.clearContents()
        pb.setString(prompt.content, forType: .string)
        withAnimation { copiedPromptID = prompt.id }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { copiedPromptID = nil }
        }
    }
}
