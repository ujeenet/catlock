import Foundation

/// Spots a trackpad or mouse button that is held down without moving.
public struct PressDetector {
    public var rules = CatRules.standard.trackpad
    private var start: (time: TimeInterval, x: Double, y: Double)?

    public init() {}

    public mutating func down(x: Double, y: Double, at time: TimeInterval) {
        start = (time, x, y)
    }

    public mutating func moved(x: Double, y: Double) {
        guard let start else { return }
        if hypot(x - start.x, y - start.y) > rules.movement { self.start = nil }
    }

    public mutating func up() {
        start = nil
    }

    public func isCat(at time: TimeInterval) -> Bool {
        guard let start, rules.seconds > 0 else { return false }
        return time - start.time >= rules.seconds
    }
}
