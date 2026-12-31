import Foundation

/// Spots something resting on the trackpad without clicking.
public struct TouchDetector {
    /// How far a touch may wander and still count as still, as a fraction of the trackpad.
    static let movement = 0.05

    private struct Touch {
        var time: TimeInterval
        var x: Double
        var y: Double
        var reported = false
    }

    public var seconds = 0.0
    private var touches: [Int: Touch] = [:]

    public init() {}

    /// Takes everything now touching the trackpad. Returns true once for each touch that rests long enough.
    public mutating func update(_ contacts: [(id: Int, x: Double, y: Double)], at time: TimeInterval) -> Bool {
        guard seconds > 0 else {
            touches.removeAll()
            return false
        }
        var current: [Int: Touch] = [:]
        var cat = false
        for contact in contacts {
            var touch = touches[contact.id] ?? Touch(time: time, x: contact.x, y: contact.y)
            if hypot(contact.x - touch.x, contact.y - touch.y) > Self.movement {
                touch = Touch(time: time, x: contact.x, y: contact.y)
            }
            if !touch.reported && time - touch.time >= seconds {
                touch.reported = true
                cat = true
            }
            current[contact.id] = touch
        }
        touches = current
        return cat
    }
}
