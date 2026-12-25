import AppKit

/// Floating window shown while the keyboard is locked.
final class LockPanel: NSObject {
    var onUnlock: () -> Void = {}

    private lazy var panel: NSPanel = {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 360, height: 150),
                            styleMask: [.titled, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.title = "catlock"
        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false

        let label = NSTextField(wrappingLabelWithString:
            "🐈 Cat detected. Keyboard locked.\n\nType “human” or click Unlock.")
        label.alignment = .center
        let button = NSButton(title: "Unlock", target: self, action: #selector(unlock))
        let stack = NSStackView(views: [label, button])
        stack.orientation = .vertical
        stack.spacing = 16
        stack.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        panel.contentView = stack
        return panel
    }()

    func show() {
        panel.center()
        panel.orderFrontRegardless()
    }

    func hide() { panel.orderOut(nil) }

    @objc private func unlock() { onUnlock() }
}
