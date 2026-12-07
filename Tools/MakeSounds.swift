// Generates Crown Lock's sound effects as short 16-bit mono WAV files.
// Run from the project folder: swift Tools/MakeSounds.swift
import Foundation

let sampleRate = 44_100.0

/// A tone with an exponential decay, optionally sliding in pitch.
func tone(_ frequency: Double, to endFrequency: Double? = nil, seconds: Double,
          decay: Double, volume: Double) -> [Double] {
    let count = Int(seconds * sampleRate)
    var phase = 0.0
    return (0..<count).map { index in
        let time = Double(index) / sampleRate
        let progress = time / seconds
        let freq = frequency + ((endFrequency ?? frequency) - frequency) * progress
        phase += 2 * .pi * freq / sampleRate
        return sin(phase) * exp(-time * decay) * volume
    }
}

/// A burst of noise with a fast decay: the "clack" of metal on metal.
func noise(seconds: Double, decay: Double, volume: Double) -> [Double] {
    var generator = SystemRandomNumberGenerator()
    let count = Int(seconds * sampleRate)
    return (0..<count).map { index in
        let time = Double(index) / sampleRate
        return Double.random(in: -1...1, using: &generator) * exp(-time * decay) * volume
    }
}

func mix(_ layers: [Double]...) -> [Double] {
    let length = layers.map(\.count).max() ?? 0
    return (0..<length).map { index in
        layers.reduce(0) { $0 + (index < $1.count ? $1[index] : 0) }
    }
}

func silence(_ seconds: Double) -> [Double] { Array(repeating: 0, count: Int(seconds * sampleRate)) }

func write(_ samples: [Double], to name: String, in folder: URL) throws {
    var data = Data()
    func append<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
    let pcm = samples.map { Int16(max(-1, min(1, $0)) * Double(Int16.max)) }
    data.append(contentsOf: Array("RIFF".utf8)); append(UInt32(36 + pcm.count * 2))
    data.append(contentsOf: Array("WAVEfmt ".utf8)); append(UInt32(16)); append(UInt16(1)); append(UInt16(1))
    append(UInt32(sampleRate)); append(UInt32(sampleRate * 2)); append(UInt16(2)); append(UInt16(16))
    data.append(contentsOf: Array("data".utf8)); append(UInt32(pcm.count * 2))
    pcm.forEach { append($0) }
    try data.write(to: folder.appendingPathComponent("\(name).wav"))
}

let folder = URL(fileURLWithPath: "Watch/Sounds", isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

let sounds: [String: [Double]] = [
    // Near the real number: a firm, bright tick. Near a decoy: a softer one.
    "tickReal": mix(tone(2_400, seconds: 0.03, decay: 160, volume: 0.7), noise(seconds: 0.01, decay: 600, volume: 0.3)),
    "tickDecoy": tone(2_000, seconds: 0.02, decay: 220, volume: 0.3),
    // On the number: a deep thunk. On a decoy: a lighter one.
    "gateReal": mix(tone(180, to: 120, seconds: 0.18, decay: 22, volume: 0.9), noise(seconds: 0.02, decay: 300, volume: 0.4)),
    "gateDecoy": tone(240, to: 200, seconds: 0.1, decay: 40, volume: 0.45),
    // A pin dropping into place.
    "pinSet": mix(noise(seconds: 0.05, decay: 120, volume: 0.6), tone(420, seconds: 0.08, decay: 50, volume: 0.5)),
    // A wrong guess: a short low buzz.
    "strike": tone(110, to: 90, seconds: 0.22, decay: 10, volume: 0.6),
    // The vault opening: a clunk, then a rising two-note chime.
    "open": mix(noise(seconds: 0.08, decay: 60, volume: 0.6),
                tone(150, seconds: 0.2, decay: 18, volume: 0.7),
                silence(0.12) + tone(660, seconds: 0.35, decay: 6, volume: 0.35),
                silence(0.24) + tone(990, seconds: 0.45, decay: 5, volume: 0.35)),
    // Locked out: two falling tones.
    "fail": mix(tone(330, to: 260, seconds: 0.2, decay: 8, volume: 0.5),
                silence(0.18) + tone(220, to: 160, seconds: 0.3, decay: 6, volume: 0.5))
]

for (name, samples) in sounds.sorted(by: { $0.key < $1.key }) {
    try write(samples, to: name, in: folder)
    print("Wrote \(name).wav (\(String(format: "%.2f", Double(samples.count) / sampleRate)) s)")
}
