import Cocoa
import SwiftUI

final class WindowHelper: NSObject, NSWindowDelegate {
    private static var controllers: [NSWindowController] = []
    private static let shared = WindowHelper()

    static func openManagerWindow() {
        // Verificar si ya existe una ventana abierta y traerla al frente
        if let existingController = controllers.first,
           let existingWindow = existingController.window,
           existingWindow.isVisible {
            NSApp.activate(ignoringOtherApps: true)
            existingWindow.makeKeyAndOrderFront(nil)
            return
        }
        
        // Limpiar controladores de ventanas cerradas
        controllers.removeAll { $0.window == nil || !$0.window!.isVisible }
        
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
        window.delegate = shared

        let controller = NSWindowController(window: window)
        controllers.append(controller) // mantener referencia

        NSApp.activate(ignoringOtherApps: true)
        controller.showWindow(nil)
        window.makeKeyAndOrderFront(nil)
    }
    
    // MARK: - NSWindowDelegate
    
    func windowWillClose(_ notification: Notification) {
        // Limpiar la referencia cuando la ventana se cierra
        if let closingWindow = notification.object as? NSWindow {
            WindowHelper.controllers.removeAll { $0.window === closingWindow }
        }
    }
}

