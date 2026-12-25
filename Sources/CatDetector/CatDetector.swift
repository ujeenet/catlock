import Foundation

/// Decides whether the keys currently held down look like a paw rather than fingers.
public struct CatDetector {
    /// This many keys held at once, anywhere on the keyboard, is a cat.
    static let anywhereLimit = 5
    /// This many neighbouring keys held at once is a cat.
    static let clusterLimit = 4
    /// Three neighbouring keys are a cat only if they stay down this long.
    public static let restingTime: TimeInterval = 0.5

    private var held: [Int: TimeInterval] = [:]

    public init() {}

    public mutating func keyDown(_ code: Int, at time: TimeInterval) -> Bool {
        if held[code] == nil { held[code] = time }
        return isCat(at: time)
    }

    public mutating func keyUp(_ code: Int) {
        held[code] = nil
    }

    public mutating func reset() {
        held.removeAll()
    }

    public func isCat(at time: TimeInterval) -> Bool {
        if held.count >= Self.anywhereLimit { return true }
        return clusters().contains { cluster in
            if cluster.count >= Self.clusterLimit { return true }
            guard cluster.count == 3 else { return false }
            let formed = cluster.compactMap { held[$0] }.max() ?? time
            return time - formed >= Self.restingTime
        }
    }

    /// Groups held keys that physically touch each other.
    private func clusters() -> [[Int]] {
        var remaining = Set(held.keys)
        var result: [[Int]] = []
        while let first = remaining.popFirst() {
            var cluster = [first]
            var index = 0
            while index < cluster.count {
                let near = remaining.filter { Self.adjacent(cluster[index], $0) }
                remaining.subtract(near)
                cluster.append(contentsOf: near)
                index += 1
            }
            result.append(cluster)
        }
        return result
    }

    static func adjacent(_ a: Int, _ b: Int) -> Bool {
        guard let p = positions[a], let q = positions[b] else { return false }
        return hypot(p.x - q.x, p.y - q.y) <= 1.5
    }

    /// Physical key positions (in key widths) by macOS virtual key code.
    private static let positions: [Int: (x: Double, y: Double)] = {
        var map: [Int: (x: Double, y: Double)] = [:]
        func row(_ y: Double, from x: Double, _ codes: [Int]) {
            for (i, code) in codes.enumerated() { map[code] = (x + Double(i), y) }
        }
        row(0, from: 0, [50, 18, 19, 20, 21, 23, 22, 26, 28, 25, 29, 27, 24, 51])
        row(1, from: 1.5, [12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33, 30, 42])
        row(2, from: 1.75, [0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39, 36])
        row(3, from: 2.25, [6, 7, 8, 9, 11, 45, 46, 43, 47, 44])
        row(4, from: 6, [49])
        row(4, from: 12, [123, 125, 124])
        map[126] = (13, 3.5)
        return map
    }()
}
