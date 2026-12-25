import AppKit
import CatDetector

/// Watches the keyboard through an event tap and swallows input while locked.
final class KeyboardLock {
    /// Virtual key codes for h-u-m-a-n, so unlocking works in any input language.
    private static let unlockCodes = [4, 32, 46, 0, 45]
    private static let mediaKeyType: UInt32 = 14 // NX_SYSDEFINED

    private(set) var isLocked = false
    var isPaused = false
    var onChange: () -> Void = {}
    var onCat: () -> Void = {}

    private var detector = CatDetector()
    private var typed: [Int] = []
    private var tap: CFMachPort?
    private var lastEvent: TimeInterval = 0
    private var lastFlags: UInt64 = 0

    func start() -> Bool {
        let types = [CGEventType.keyDown.rawValue, CGEventType.keyUp.rawValue,
                     CGEventType.flagsChanged.rawValue, Self.mediaKeyType]
        let mask = types.reduce(CGEventMask(0)) { $0 | (1 << $1) }
        let callback: CGEventTapCallBack = { _, type, event, info in
            let lock = Unmanaged<KeyboardLock>.fromOpaque(info!).takeUnretainedValue()
            return lock.handle(type, event) ? Unmanaged.passUnretained(event) : nil
        }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
            eventsOfInterest: mask, callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return false }
        self.tap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return true
    }

    func setLocked(_ locked: Bool) {
        isLocked = locked
        typed.removeAll()
        // Keep tracking a paw that is still down after locking.
        if !locked { detector.reset() }
        onChange()
    }

    /// Returns true if the event should reach other apps.
    private func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            detector.reset()
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return true
        }

        let now = ProcessInfo.processInfo.systemUptime
        // A missed key-up (e.g. during a password prompt) must not leave a key "held" forever.
        if now - lastEvent > 10 { detector.reset() }
        lastEvent = now

        let code = Int(event.getIntegerValueField(.keyboardEventKeycode))
        switch type {
        case .keyDown:
            if isLocked {
                if detector.keyDown(code, at: now) { onCat() }
                if event.getIntegerValueField(.keyboardEventAutorepeat) == 0 { checkUnlock(code) }
                return false
            }
            if isPaused { return true }
            if detector.keyDown(code, at: now) {
                lockForCat()
                return false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + CatDetector.restingTime) { [weak self] in
                self?.checkResting()
            }
            return true
        case .keyUp:
            // Always let releases through so no app is left with a stuck key.
            detector.keyUp(code)
            return true
        case .flagsChanged:
            let flags = event.flags.rawValue & 0x00FF_0000
            let isRelease = flags & ~lastFlags == 0
            lastFlags = flags
            return !isLocked || isRelease
        default:
            return !isLocked
        }
    }

    private func checkResting() {
        guard !isLocked, !isPaused else { return }
        if detector.isCat(at: ProcessInfo.processInfo.systemUptime) { lockForCat() }
    }

    private func lockForCat() {
        setLocked(true)
        onCat()
    }

    private func checkUnlock(_ code: Int) {
        typed = Array((typed + [code]).suffix(Self.unlockCodes.count))
        if typed == Self.unlockCodes { setLocked(false) }
    }
}
