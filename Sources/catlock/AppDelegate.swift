import AppKit
import ApplicationServices

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let lock = KeyboardLock()
    private let panel = LockPanel()
    private let meow = Meow()
    private let purr = Purr()
    private let purrItem = NSMenuItem(title: "Purr", action: #selector(togglePurr), keyEquivalent: "")
    private let meowItem = NSMenuItem(title: "Meow", action: #selector(toggleMeow), keyEquivalent: "")
    private let lockItem = NSMenuItem(title: "Lock keyboard", action: #selector(toggleLock), keyEquivalent: "")
    private let pauseItem = NSMenuItem(title: "Pause cat detection", action: #selector(togglePause), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let quitItem = NSMenuItem(title: "Quit catlock", action: #selector(quit), keyEquivalent: "")
        for item in [lockItem, pauseItem, meowItem, purrItem, quitItem] {
            item.target = self
            menu.addItem(item)
        }
        statusItem.menu = menu
        UserDefaults.standard.register(defaults: ["meow": true, "purr": true])
        meowItem.state = UserDefaults.standard.bool(forKey: "meow") ? .on : .off

        purrItem.state = UserDefaults.standard.bool(forKey: "purr") ? .on : .off
        lock.onCat = { [weak self] in
            if self?.meowItem.state == .on { self?.meow.play() }
            self?.startPurring()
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
        if !lock.isLocked { purr.stop() }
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

    /// Purrs once the meow is over, if the cat has not been shooed away by then.
    private func startPurring() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { [weak self] in
            guard let self, self.lock.isLocked, self.purrItem.state == .on else { return }
            self.purr.start()
        }
    }

    @objc private func togglePurr() {
        purrItem.state = purrItem.state == .on ? .off : .on
        UserDefaults.standard.set(purrItem.state == .on, forKey: "purr")
        if purrItem.state == .off { purr.stop() }
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
