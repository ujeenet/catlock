import AppKit
import ApplicationServices
import CatDetector
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let lock = KeyboardLock()
    private let panel = LockPanel()
    private let purr = Purr()
    private let rulesFile = RulesFile()
    private let settingsItem = NSMenuItem(title: "Settings…", action: #selector(showSettings), keyEquivalent: "")
    private var settingsWindow: NSWindow?
    private let purrItem = NSMenuItem(title: "Purr", action: #selector(togglePurr), keyEquivalent: "")
    private let lockItem = NSMenuItem(title: "Lock keyboard", action: #selector(toggleLock), keyEquivalent: "")
    private let pauseItem = NSMenuItem(title: "Pause cat detection", action: #selector(togglePause), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        let quitItem = NSMenuItem(title: "Quit catlock", action: #selector(quit), keyEquivalent: "")
        for item in [lockItem, pauseItem, purrItem, settingsItem, quitItem] {
            item.target = self
            menu.addItem(item)
        }
        statusItem.menu = menu
        UserDefaults.standard.register(defaults: ["purr": true])

        purrItem.state = UserDefaults.standard.bool(forKey: "purr") ? .on : .off
        lock.onCat = { [weak self] in
            if self?.purrItem.state == .on { self?.purr.start() }
        }
        lock.onChange = { [weak self] in self?.refresh() }
        panel.onUnlock = { [weak self] in self?.lock.setLocked(false) }

        loadRules()
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.loadRules() }
        RunLoop.main.add(timer, forMode: .common)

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

    @objc private func togglePurr() { setPurr(purrItem.state != .on) }

    private func setPurr(_ on: Bool) {
        purrItem.state = on ? .on : .off
        UserDefaults.standard.set(on, forKey: "purr")
        if !on { purr.stop() }
    }

    private func loadRules() {
        if let rules = rulesFile.reload() { lock.rules = rules }
        settingsItem.title = rulesFile.error == nil ? "Settings…" : "⚠️ Rules file has an error…"
        settingsItem.toolTip = rulesFile.error
    }

    @objc private func showSettings() {
        loadRules()
        if settingsWindow?.isVisible != true {
            let model = SettingsModel(
                rules: lock.rules,
                purr: purrItem.state == .on,
                error: rulesFile.error.map { "The rules file has an error; saving here replaces it. \($0)" },
                save: { [weak self] in self?.saveRules($0) },
                setPurr: { [weak self] in self?.setPurr($0) })
            let window = NSWindow(contentViewController: NSHostingController(rootView: SettingsView(model: model)))
            window.title = "catlock Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    /// Applies and stores rules from the settings window; returns why it could not.
    private func saveRules(_ rules: CatRules) -> String? {
        do {
            try rules.validate()
            try rulesFile.save(rules)
        } catch {
            return error.localizedDescription
        }
        lock.rules = rules
        loadRules()
        return nil
    }

    @objc private func quit() { NSApp.terminate(nil) }
}
