import Foundation

/// Reports what is touching the trackpad, clicked or not.
///
/// macOS has no public API for this, so it loads the private MultitouchSupport framework.
/// If that changes, `start` returns false and everything else keeps working.
enum TrackpadTouches {
    typealias Contact = (id: Int, x: Double, y: Double)

    private typealias Callback = @convention(c)
        (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Double, Int32) -> Int32
    private typealias CreateList = @convention(c) () -> Unmanaged<CFArray>?
    private typealias Register = @convention(c) (UnsafeMutableRawPointer, Callback) -> Void
    private typealias Start = @convention(c) (UnsafeMutableRawPointer, Int32) -> Void

    private static var handler: ([Contact]) -> Void = { _ in }
    private static var devices: CFArray?

    /// Calls `handler` on the main thread for every frame from the trackpads present now.
    static func start(_ handler: @escaping ([Contact]) -> Void) -> Bool {
        let path = "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport"
        guard let library = dlopen(path, RTLD_NOW),
              let create = dlsym(library, "MTDeviceCreateList"),
              let register = dlsym(library, "MTRegisterContactFrameCallback"),
              let begin = dlsym(library, "MTDeviceStart"),
              let list = unsafeBitCast(create, to: CreateList.self)()?.takeRetainedValue()
        else { return false }
        self.handler = handler
        devices = list
        for index in 0..<CFArrayGetCount(list) {
            guard let value = CFArrayGetValueAtIndex(list, index) else { continue }
            let device = UnsafeMutableRawPointer(mutating: value)
            unsafeBitCast(register, to: Register.self)(device, callback)
            unsafeBitCast(begin, to: Start.self)(device, 0)
        }
        return true
    }

    /// Runs on the framework's own thread. Offsets describe its 96-byte touch record.
    private static let callback: Callback = { _, touches, count, _, _ in
        var contacts: [Contact] = []
        if let touches {
            for index in 0..<Int(count) {
                let touch = touches + index * 96
                let state = touch.load(fromByteOffset: 20, as: Int32.self)
                // 3 and 4 are touching; other states are hovering or lifting.
                guard state == 3 || state == 4 else { continue }
                contacts.append((id: Int(touch.load(fromByteOffset: 16, as: Int32.self)),
                                 x: Double(touch.load(fromByteOffset: 32, as: Float.self)),
                                 y: Double(touch.load(fromByteOffset: 36, as: Float.self))))
            }
        }
        DispatchQueue.main.async { handler(contacts) }
        return 0
    }
}
