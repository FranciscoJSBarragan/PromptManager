import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusBarController = StatusBarController()
        // Pre-cargar datos si es necesario
        _ = PromptStore.shared
        
        // Configurar la aplicación para que no termine cuando se cierran todas las ventanas
        NSApp.setActivationPolicy(.accessory)
        
        if ProcessInfo.processInfo.arguments.contains("--ui-tests-open-manager") {
            WindowHelper.openManagerWindow()
        }
    }
    
    // Evitar que la app se cierre cuando se cierra la última ventana
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
    
    // Permitir reabrir la ventana si el usuario hace clic en el icono del dock (si se muestra temporalmente)
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            WindowHelper.openManagerWindow()
        }
        return true
    }
}
