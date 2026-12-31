import Foundation

/// What counts as a cat. Users tune these in a JSON file.
public struct CatRules: Codable, Equatable {
    public struct KeyRule: Codable, Equatable {
        /// How many keys must be held at once.
        public var count: Int
        /// Whether those keys must physically touch each other.
        public var neighbours: Bool
        /// How long they must all stay down. 0 means immediately.
        public var seconds: Double

        public init(count: Int, neighbours: Bool, seconds: Double) {
            self.count = count
            self.neighbours = neighbours
            self.seconds = seconds
        }
    }

    public struct Trackpad: Codable, Equatable {
        /// How long a click must be held. 0 turns trackpad detection off.
        public var seconds: Double
        /// A press that moves further than this many points is a drag, not a cat.
        public var movement: Double
        /// How long a finger or paw must rest on the trackpad without clicking. 0 turns this off.
        public var touchSeconds: Double

        public init(seconds: Double, movement: Double, touchSeconds: Double = 0) {
            self.seconds = seconds
            self.movement = movement
            self.touchSeconds = touchSeconds
        }

        public init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            seconds = try values.decode(Double.self, forKey: .seconds)
            movement = try values.decode(Double.self, forKey: .movement)
            // Missing from files written by earlier versions.
            touchSeconds = try values.decodeIfPresent(Double.self, forKey: .touchSeconds) ?? 0
        }
    }

    public var keys: [KeyRule]
    public var trackpad: Trackpad

    public static let standard = CatRules(
        keys: [
            KeyRule(count: 5, neighbours: false, seconds: 0),
            KeyRule(count: 4, neighbours: true, seconds: 0),
            KeyRule(count: 3, neighbours: true, seconds: 0.5),
            KeyRule(count: 2, neighbours: false, seconds: 1),
        ],
        trackpad: Trackpad(seconds: 2, movement: 10))

    public struct Invalid: LocalizedError {
        public let errorDescription: String?
    }

    public static func decode(_ data: Data) throws -> CatRules {
        let rules = try JSONDecoder().decode(CatRules.self, from: data)
        try rules.validate()
        return rules
    }

    public func validate() throws {
        for rule in keys {
            if rule.count < 1 || rule.seconds < 0 {
                throw Invalid(errorDescription: "count must be at least 1 and seconds at least 0")
            }
            // Otherwise every key press would lock, including the ones used to fix this file.
            if rule.count == 1 && rule.seconds < 1 {
                throw Invalid(errorDescription: "a rule with count 1 needs seconds of at least 1")
            }
        }
        if trackpad.seconds < 0 || trackpad.movement < 0 || trackpad.touchSeconds < 0 {
            throw Invalid(errorDescription: "trackpad values cannot be negative")
        }
    }
}
