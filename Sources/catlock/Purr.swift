import AppKit

/// Loops a randomly chosen purr recording until stopped.
final class Purr {
    private let recordings = Purr.findRecordings()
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

    /// Looks where Homebrew installs the sounds, then in the source checkout.
    private static func findRecordings() -> [URL] {
        var folders: [URL] = []
        if let binary = Bundle.main.executableURL?.resolvingSymlinksInPath() {
            folders.append(binary.deletingLastPathComponent().deletingLastPathComponent()
                .appendingPathComponent("share/catlock"))
        }
        folders.append(URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Sounds").standardizedFileURL)
        for folder in folders {
            let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
            let sounds = files.filter { $0.pathExtension == "mp3" }
            if !sounds.isEmpty { return sounds }
        }
        return []
    }
}
