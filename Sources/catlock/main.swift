import AppKit

let version = "1.1.1"

if CommandLine.arguments.contains("--version") {
    print("catlock \(version)")
    exit(0)
}

if CommandLine.arguments.contains("--purr") {
    let purr = Purr()
    guard purr.start() else {
        print("catlock: no purr recordings found")
        exit(1)
    }
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 6))
    exit(0)
}

// Shows the lock window and purrs for a few seconds, without locking anything.
if CommandLine.arguments.contains("--preview") {
    NSApplication.shared.setActivationPolicy(.accessory)
    let panel = LockPanel()
    let purr = Purr()
    panel.show()
    purr.start()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 6))
    print(panel.isShowingCat ? "cat shown" : "catlock: the animation did not load")
    exit(panel.isShowingCat ? 0 : 1)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
