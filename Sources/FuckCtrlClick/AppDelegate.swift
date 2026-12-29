import AppKit
import ServiceManagement

/// Follows the frontmost app and owns the menu bar item.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let filter = ClickFilter()
    private let targets = TargetApps()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    private var frontmostID: String? { NSWorkspace.shared.frontmostApplication?.bundleIdentifier }
    private var isIconHidden: Bool {
        get { UserDefaults.standard.bool(forKey: "iconHidden") }
        set { UserDefaults.standard.set(newValue, forKey: "iconHidden") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.button?.image = NSImage(systemSymbolName: "cursorarrow.click", accessibilityDescription: "FuckCtrlClick")
        statusItem.menu = NSMenu()
        statusItem.menu?.delegate = self
        statusItem.isVisible = !isIconHidden
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(refresh), name: NSWorkspace.didActivateApplicationNotification, object: nil)
        askForAccess()
        refresh()
    }

    // opening the running app again shows the menu, the only way in while the icon is hidden
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        DispatchQueue.main.async {
            self.statusItem.menu?.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
            NSApp.hide(nil) // hands the focus back
        }
        return false
    }

    // not while the menu is open, it hangs off the icon
    func menuDidClose(_ menu: NSMenu) { statusItem.isVisible = !isIconHidden }

    // built on open, nothing to keep up to date in the background
    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
        menu.removeAllItems()
        if !AXIsProcessTrusted() {
            menu.addItem(item("Allow in Accessibility settings…", #selector(askForAccess)))
            menu.addItem(.separator())
        }
        menu.addItem(.sectionHeader(title: "Ctrl + click stays a left click in"))
        menu.addItem(checkbox("Everywhere", #selector(toggleEverywhere), isOn: targets.everywhere))
        var ids = targets.ids
        if let frontmostID, frontmostID != Bundle.main.bundleIdentifier, !ids.contains(frontmostID) { ids.append(frontmostID) }
        for id in ids {
            let app = checkbox(name(of: id), #selector(toggleApp), isOn: targets.ids.contains(id))
            app.representedObject = id
            app.isHidden = targets.everywhere
            menu.addItem(app)
        }
        menu.addItem(.separator())
        menu.addItem(checkbox("Open at Login", #selector(toggleLogin), isOn: SMAppService.mainApp.status == .enabled))
        menu.addItem(checkbox("Show in Menu Bar", #selector(toggleIcon), isOn: !isIconHidden))
        menu.addItem(item("Quit", #selector(quit), key: "q"))
    }

    private func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    // a plain item closes the menu on click, a control inside a view doesn't
    private func checkbox(_ title: String, _ action: Selector, isOn: Bool) -> NSMenuItem {
        let box = NSButton(checkboxWithTitle: title, target: self, action: action)
        box.state = isOn ? .on : .off
        let row = NSStackView(views: [box])
        row.edgeInsets = NSEdgeInsets(top: 4, left: 16, bottom: 4, right: 16)
        row.frame.size = row.fittingSize
        let item = NSMenuItem()
        item.view = row
        return item
    }

    private func name(of id: String) -> String {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: id)?.deletingPathExtension().lastPathComponent ?? id
    }

    @objc private func refresh() { filter.setActive(targets.isActive(in: frontmostID)) }

    @objc private func askForAccess() {
        AXIsProcessTrustedWithOptions(["AXTrustedCheckOptionPrompt": true] as CFDictionary)
    }

    // terminate(_:) directly would get an icon from macOS 26 and push the row out of line
    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func toggleIcon() { isIconHidden.toggle() }

    @objc private func toggleApp(_ sender: NSButton) {
        guard let id = sender.enclosingMenuItem?.representedObject as? String else { return }
        targets.toggle(id)
        refresh()
    }

    @objc private func toggleEverywhere() {
        targets.everywhere.toggle()
        for app in statusItem.menu?.items ?? [] where app.representedObject != nil { app.isHidden = targets.everywhere }
        refresh()
    }

    @objc private func toggleLogin(_ sender: NSButton) {
        let login = SMAppService.mainApp
        defer { sender.state = login.status == .enabled ? .on : .off }
        do {
            if login.status == .enabled { try login.unregister() } else { try login.register() }
        } catch {
            NSApp.presentError(error)
        }
    }
}
