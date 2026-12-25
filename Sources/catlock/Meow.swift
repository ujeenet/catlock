import AppKit

/// A synthesized meow, so no audio file has to be shipped.
final class Meow {
    private let sound = NSSound(data: Meow.wav())
    private var last: TimeInterval = -.infinity

    /// Plays at most once every three seconds, however long the cat stays.
    func play() {
        let now = ProcessInfo.processInfo.systemUptime
        guard now - last >= 3 else { return }
        last = now
        sound?.play()
    }

    /// A voice-like tone: pitch rises then falls while the vowel moves from "ee" to "ow".
    private static func wav() -> Data {
        let rate = 44_100.0, duration = 0.8
        var phase = 0.0
        let samples: [Double] = (0..<Int(rate * duration)).map { i in
            let t = Double(i) / (rate * duration) // 0...1
            let pitch = 480 + 280 * sin(.pi * min(t * 1.3, 1)) - 130 * t
            phase += 2 * .pi * pitch * (1 + 0.015 * sin(2 * .pi * 6 * t)) / rate
            let formant = 2600 - 1900 * t
            let tone = (1...8).reduce(0.0) { sum, n in
                let distance = (Double(n) * pitch - formant) / 500
                return sum + sin(Double(n) * phase) * (exp(-distance * distance) + 0.3 / Double(n))
            }
            let envelope = min(t / 0.12, 1) * min((1 - t) / 0.35, 1)
            return tone * envelope
        }

        return wavFile(samples, rate: Int(rate), volume: 0.8)
    }
}
