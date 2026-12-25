import AppKit

/// A synthesized purr that loops until stopped.
final class Purr {
    private let sound: NSSound? = {
        let sound = NSSound(data: Purr.breath())
        sound?.loops = true
        return sound
    }()

    func start() {
        if sound?.isPlaying == false { sound?.play() }
    }

    func stop() { sound?.stop() }

    /// One breath in and out: a rumble chopped into about 25 pulses a second.
    /// The rumble sits above 80 Hz because laptop speakers cannot play lower.
    private static func breath() -> Data {
        let rate = 44_100, inhale = 1.3, exhale = 1.7
        var noise = 0.0, phase = 0.0, pulse = 0.0
        var generator = SystemRandomNumberGenerator()
        let samples: [Double] = (0..<Int(Double(rate) * (inhale + exhale))).map { i in
            let t = Double(i) / Double(rate)
            let breathingIn = t < inhale
            let progress = breathingIn ? t / inhale : (t - inhale) / exhale
            pulse = (pulse + (breathingIn ? 27.0 : 23.0) / Double(rate)).truncatingRemainder(dividingBy: 1)
            phase += 2 * .pi * 90 / Double(rate)
            noise += 0.08 * (Double.random(in: -1...1, using: &generator) - noise)
            let rumble = sin(phase) + 0.6 * sin(2 * phase) + 0.35 * sin(3 * phase) + 4 * noise
            let strength = (breathingIn ? 0.7 : 1.0) * pow(sin(.pi * progress), 0.5)
            return rumble * exp(-5 * pulse) * min(pulse / 0.08, 1) * strength
        }
        return wavFile(samples, rate: rate, volume: 0.6)
    }
}
