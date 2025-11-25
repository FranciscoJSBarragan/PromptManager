import SwiftUI
import AppKit

@main
struct PromptManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup("Gestor de Prompts") {
            PromptManagerView()
                .environment(\.managedObjectContext, PersistenceController.shared.viewContext)
                .environmentObject(PromptStore.shared)
        }
    }
}
