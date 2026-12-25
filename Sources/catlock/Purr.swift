import AppKit

/// Loops a randomly chosen purr recording until stopped.
final class Purr {
    private let recordings = resources(withExtension: "mp3", sourceFolder: "Sounds")
    private var current: URL?
    private var sound: NSSound?

    /// Returns false if there is no recording to play.
    @discardableResult
    func start() -> Bool {
        if sound?.isPlaying == true { return true }
        // Avoid the same cat twice in a row.
        let others = recordings.filter { $0 != current }
        current = others.randomElement() ?? recordings.first
        sound = current.flatMap { NSSound(contentsOf: $0, byReference: true) }
        sound?.loops = true
        return sound?.play() ?? false
    }

    func stop() { sound?.stop() }
}
