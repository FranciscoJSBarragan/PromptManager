import SwiftUI
import AppKit

@main
struct PromptManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Usamos Settings como scene mínima ya que la app es una menu bar app
        // La ventana principal se abre manualmente desde WindowHelper
        Settings {
            EmptyView()
        }
    }
}
