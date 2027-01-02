import AppKit

@main final class ChudApp: NSObject, NSApplicationDelegate {
    private var panel: NotchPanel!
    private var menuBarItem: NSStatusItem!

    static func main() {
        let app = NSApplication.shared
        let chud = ChudApp()
        app.delegate = chud
        app.setActivationPolicy(.accessory)  // no Dock icon
        app.mainMenu = .editShortcuts
        withExtendedLifetime(chud) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        quitOtherCopies()
        let updates = UpdateChecker()
        panel = NotchPanel(
            store: TodoStore(file: .applicationSupportDirectory.appending(path: "Chud/todos.json")), updates: updates)
        updates.start()
        addMenuBarItem()
    }

    /// Opening Chud again, from Spotlight or Applications, opens the panel.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        panel.openByHand()
        return false
    }

    private func addMenuBarItem() {
        menuBarItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = menuBarItem.button else { return }
        let icon = Icon.menubar.nsImage
        icon.size = NSSize(width: 18, height: 18)
        button.image = icon
        button.toolTip = "Open or close Chud"
        button.setAccessibilityLabel("Open or close Chud")
        button.target = self
        button.action = #selector(togglePanel)
    }

    @objc private func togglePanel() { panel.toggleByHand() }

    /// Two copies would draw two panels and overwrite each other's list. The newest one wins.
    private func quitOtherCopies() {
        guard let id = Bundle.main.bundleIdentifier else { return }
        for copy in NSRunningApplication.runningApplications(withBundleIdentifier: id) where copy != .current {
            copy.terminate()
        }
    }
}
