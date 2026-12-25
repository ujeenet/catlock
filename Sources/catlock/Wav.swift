import Foundation

/// Packs samples into an in-memory 16-bit mono WAV file, scaled to the given volume.
func wavFile(_ samples: [Double], rate: Int, volume: Double) -> Data {
    let peak = samples.map(abs).max() ?? 1
    var data = Data()
    func put<T: FixedWidthInteger>(_ value: T) {
        withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
    let size = UInt32(samples.count * 2)
    data.append(contentsOf: Array("RIFF".utf8)); put(36 + size)
    data.append(contentsOf: Array("WAVEfmt ".utf8))
    put(UInt32(16)); put(UInt16(1)); put(UInt16(1)) // PCM, mono
    put(UInt32(rate)); put(UInt32(rate * 2)); put(UInt16(2)); put(UInt16(16))
    data.append(contentsOf: Array("data".utf8)); put(size)
    for sample in samples { put(Int16(sample / peak * volume * Double(Int16.max))) }
    return data
}
