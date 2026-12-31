import CatDetector
import Foundation

/// The user's rules, read from ~/.config/catlock/rules.json and reloaded when it changes.
final class RulesFile {
    let url = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent(".config/catlock/rules.json")
    /// Why the file was rejected; the last good rules stay in use.
    private(set) var error: String?
    private var modified: Date?

    /// Returns new rules if the file changed and is valid. Creates the file if it is missing.
    func reload() -> CatRules? {
        if !FileManager.default.fileExists(atPath: url.path) { create() }
        let date = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
        guard date != modified else { return nil }
        modified = date
        do {
            let rules = try CatRules.decode(Data(contentsOf: url))
            error = nil
            return rules
        } catch {
            self.error = String(describing: error)
            return nil
        }
    }

    private func create() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? encoder.encode(CatRules.standard).write(to: url)
    }
}
