import Cocoa
import SwiftUI

final class StatusBarController {
    private let statusItem: NSStatusItem
    private let menu = NSMenu()

    init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            if let assetImage = NSImage(named: "MenuBarIcon") {
                button.image = assetImage
            } else if #available(macOS 13.0, *) {
                button.image = NSImage(systemSymbolName: "doc.on.doc", accessibilityDescription: "PromptManager")
            } else {
                button.image = NSImage(named: NSImage.touchBarTextLeftAlignTemplateName)
            }
        }
        constructMenu()
    }

    private func constructMenu() {
        menu.autoenablesItems = false

        let hostingView = NSHostingView(rootView: MenuContentView()
            .environmentObject(PromptStore.shared)
            .environment(\.managedObjectContext, PersistenceController.shared.viewContext)
        )
        hostingView.frame = NSRect(x: 0, y: 0, width: 320, height: 380)

        let containerItem = NSMenuItem()
        containerItem.view = hostingView
        menu.addItem(containerItem)

        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Salir", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
