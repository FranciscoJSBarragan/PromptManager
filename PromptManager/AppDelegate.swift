import Cocoa
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusBarController = StatusBarController()
        // Pre-cargar datos si es necesario
        _ = PromptStore.shared
        if ProcessInfo.processInfo.arguments.contains("--ui-tests-open-manager") {
            WindowHelper.openManagerWindow()
        }
    }
}
