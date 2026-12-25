import XCTest
@testable import CatDetector

final class CatDetectorTests: XCTestCase {
    private func press(_ codes: [Int], at time: TimeInterval = 0) -> (CatDetector, Bool) {
        var detector = CatDetector()
        var cat = false
        for code in codes { cat = detector.keyDown(code, at: time) }
        return (detector, cat)
    }

    func testFastTypingIsNotACat() {
        var detector = CatDetector()
        for (i, code) in [0, 1, 2, 3, 5, 4].enumerated() {
            XCTAssertFalse(detector.keyDown(code, at: Double(i) * 0.05))
            if i > 0 { detector.keyUp([0, 1, 2, 3, 5, 4][i - 1]) }
        }
    }

    func testFourNeighbouringKeysAreACat() {
        XCTAssertTrue(press([12, 13, 0, 1]).1) // q w a s
    }

    func testFiveScatteredKeysAreACat() {
        XCTAssertTrue(press([12, 15, 32, 35, 6]).1)
    }

    func testThreeNeighboursMustRest() {
        let (detector, cat) = press([0, 1, 2])
        XCTAssertFalse(cat)
        XCTAssertTrue(detector.isCat(at: 1))
    }

    func testThreeScatteredKeysAreNotACat() {
        XCTAssertFalse(press([12, 32, 47]).0.isCat(at: 10))
    }

    func testReleasedKeysDoNotCount() {
        var detector = press([0, 1, 2]).0
        detector.keyUp(1)
        XCTAssertFalse(detector.isCat(at: 10))
    }
}
