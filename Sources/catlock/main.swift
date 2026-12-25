import AppKit

let version = "0.1.0"

if CommandLine.arguments.contains("--version") {
    print("catlock \(version)")
    exit(0)
}

if CommandLine.arguments.contains("--meow") {
    Meow().play()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 1))
    exit(0)
}

if CommandLine.arguments.contains("--purr") {
    let purr = Purr()
    purr.start()
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 6))
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
