import Cocoa
import SwiftUI

final class WindowHelper {
    private static var controllers: [NSWindowController] = []

    static func openManagerWindow() {
        let contentView = PromptManagerView()
            .environment(\.managedObjectContext, PersistenceController.shared.viewContext)
            .environmentObject(PromptStore.shared)

        let hosting = NSHostingController(rootView: contentView)
        let window = NSWindow(contentViewController: hosting)
        window.title = "Gestor de Prompts"
        window.setContentSize(NSSize(width: 800, height: 600))
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.center()

        let controller = NSWindowController(window: window)
        controllers.append(controller) // mantener referencia

        NSApp.activate(ignoringOtherApps: true)
        controller.showWindow(nil)
        window.makeKeyAndOrderFront(nil)
    }
}

