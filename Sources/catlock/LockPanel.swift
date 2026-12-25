import AppKit

/// Floating window shown while the keyboard is locked.
final class LockPanel: NSObject {
    var onUnlock: () -> Void = {}

    private let cat = CatView(frame: .zero)
    var isShowingCat: Bool { cat.isShowingCat }

    private lazy var panel: NSPanel = {
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 560, height: 430),
                            styleMask: [.titled, .nonactivatingPanel],
                            backing: .buffered, defer: false)
        panel.title = "catlock"
        panel.level = .screenSaver
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.hidesOnDeactivate = false
        // Dark, to match the background of the animation.
        panel.appearance = NSAppearance(named: .darkAqua)
        panel.backgroundColor = .black

        let label = NSTextField(wrappingLabelWithString:
            "🐈 Cat detected. Keyboard locked.\n\nType “human” or click Unlock.")
        label.alignment = .center
        let button = NSButton(title: "Unlock", target: self, action: #selector(unlock))
        let stack = NSStackView(views: [cat, label, button])
        stack.orientation = .vertical
        stack.spacing = 16
        stack.edgeInsets = NSEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
        NSLayoutConstraint.activate([
            // Without fixed widths the window grows far wider than the screen.
            stack.widthAnchor.constraint(equalToConstant: 560),
            label.widthAnchor.constraint(equalToConstant: 520),
            cat.widthAnchor.constraint(equalToConstant: 560),
            cat.heightAnchor.constraint(equalToConstant: 315),
        ])
        panel.contentView = stack
        panel.setContentSize(stack.fittingSize)
        return panel
    }()

    func show() {
        if !panel.isVisible { panel.center() }
        panel.orderFrontRegardless()
        cat.play()
    }

    func hide() {
        cat.pause()
        panel.orderOut(nil)
    }

    @objc private func unlock() { onUnlock() }
}
