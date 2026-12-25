import AppKit
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let lock = KeyboardLock()
    private let panel = LockPanel()
    private let meow = Meow()
    private let meowItem = NSMenuItem(title: "Meow", action: #selector(toggleMeow), keyEquivalent: "")
    private let lockItem = NSMenuItem(title: "Lock keyboard", action: #selector(toggleLock), keyEquivalent: "")
    private let pauseItem = NSMenuItem(title: "Pause cat detection", action: #selector(togglePause), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let quitItem = NSMenuItem(title: "Quit catlock", action: #selector(quit), keyEquivalent: "")
        for item in [lockItem, pauseItem, meowItem, quitItem] {
            item.target = self
            menu.addItem(item)
        }
        statusItem.menu = menu
        UserDefaults.standard.register(defaults: ["meow": true])
        meowItem.state = UserDefaults.standard.bool(forKey: "meow") ? .on : .off

        lock.onCat = { [weak self] in
            if self?.meowItem.state == .on { self?.meow.play() }
        }
        lock.onChange = { [weak self] in self?.refresh() }
        panel.onUnlock = { [weak self] in self?.lock.setLocked(false) }

        let prompt = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(prompt)
        startWhenTrusted()
    }

    /// Waits for the user to grant Accessibility access, then installs the event tap.
    private func startWhenTrusted() {
        if AXIsProcessTrusted() && lock.start() {
            refresh()
            return
        }
        statusItem.button?.title = "🐈⚠️"
        statusItem.button?.toolTip = "Allow catlock in System Settings → Privacy & Security → Accessibility"
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.startWhenTrusted() }
    }

    private func refresh() {
        statusItem.button?.title = lock.isLocked ? "🔒" : (lock.isPaused ? "🐈💤" : "🐈")
        statusItem.button?.toolTip = nil
        lockItem.title = lock.isLocked ? "Unlock keyboard" : "Lock keyboard"
        pauseItem.state = lock.isPaused ? .on : .off
        lock.isLocked ? panel.show() : panel.hide()
    }

    @objc private func toggleLock() { lock.setLocked(!lock.isLocked) }

    @objc private func togglePause() {
        lock.isPaused.toggle()
        refresh()
    }

    @objc private func toggleMeow() {
        meowItem.state = meowItem.state == .on ? .off : .on
        UserDefaults.standard.set(meowItem.state == .on, forKey: "meow")
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
