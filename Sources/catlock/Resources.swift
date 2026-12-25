import Foundation

/// Finds bundled files where Homebrew installs them, then in the source checkout.
func resources(withExtension ext: String, sourceFolder: String) -> [URL] {
    var folders: [URL] = []
    if let binary = Bundle.main.executableURL?.resolvingSymlinksInPath() {
        folders.append(binary.deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("share/catlock"))
    }
    folders.append(URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("../../\(sourceFolder)").standardizedFileURL)
    for folder in folders {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        let matches = files.filter { $0.pathExtension == ext }
        if !matches.isEmpty { return matches }
    }
    return []
}
