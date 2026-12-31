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

    func testTwoKeysHeldLongAreACat() {
        let (detector, cat) = press([12, 47])
        XCTAssertFalse(cat)
        XCTAssertFalse(detector.isCat(at: 0.9))
        XCTAssertTrue(detector.isCat(at: 1))
    }

    func testOneKeyHeldLongIsNotACat() {
        XCTAssertFalse(press([51]).0.isCat(at: 10))
    }

    func testReleasedKeysDoNotCount() {
        var detector = press([0, 1, 2]).0
        detector.keyUp(1)
        detector.keyUp(2)
        XCTAssertFalse(detector.isCat(at: 10))
    }

    func testCustomRulesReplaceTheDefaults() {
        var detector = CatDetector()
        detector.rules.keys = [.init(count: 2, neighbours: true, seconds: 0)]
        XCTAssertFalse(detector.keyDown(12, at: 0))
        XCTAssertFalse(detector.keyDown(47, at: 0))
        XCTAssertTrue(detector.keyDown(13, at: 0))
    }

    func testHeldPressIsACatButADragIsNot() {
        var press = PressDetector()
        press.down(x: 0, y: 0, at: 0)
        press.moved(x: 3, y: 3)
        XCTAssertFalse(press.isCat(at: 1))
        XCTAssertTrue(press.isCat(at: 2))
        press.moved(x: 50, y: 0)
        XCTAssertFalse(press.isCat(at: 10))
        press.down(x: 0, y: 0, at: 0)
        press.up()
        XCTAssertFalse(press.isCat(at: 10))
    }

    func testRulesAreValidated() throws {
        let data = try JSONEncoder().encode(CatRules.standard)
        XCTAssertEqual(try CatRules.decode(data), .standard)
        let bad = #"{"keys":[{"count":1,"neighbours":false,"seconds":0}],"trackpad":{"seconds":2,"movement":10}}"#
        XCTAssertThrowsError(try CatRules.decode(Data(bad.utf8)))
    }

    func testRestingTouchIsACatOnce() {
        var touch = TouchDetector()
        touch.seconds = 5
        XCTAssertFalse(touch.update([(1, 0.5, 0.5)], at: 0))
        XCTAssertFalse(touch.update([(1, 0.8, 0.5)], at: 4)) // moved: the clock restarts
        XCTAssertFalse(touch.update([(1, 0.8, 0.5)], at: 8))
        XCTAssertTrue(touch.update([(1, 0.81, 0.5)], at: 9))
        XCTAssertFalse(touch.update([(1, 0.81, 0.5)], at: 20))
        XCTAssertFalse(touch.update([], at: 21))
        XCTAssertFalse(touch.update([(1, 0.5, 0.5)], at: 22))
    }

    func testRulesFromEarlierVersionsStillLoad() throws {
        let old = #"{"keys":[],"trackpad":{"seconds":3,"movement":10}}"#
        XCTAssertEqual(try CatRules.decode(Data(old.utf8)).trackpad.touchSeconds, 0)
    }
}
