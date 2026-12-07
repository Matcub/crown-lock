/// Small seeded RNG so lock generation is reproducible on both devices.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    /// The seed is scrambled first. SplitMix64 steps its state by a fixed
    /// constant, so raw seeds that differ by that constant (like level × the
    /// constant) would give the same numbers shifted by one step.
    init(seed: UInt64) { state = Self.mix(seed) }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return Self.mix(state)
    }

    private static func mix(_ value: UInt64) -> UInt64 {
        var mixed = value
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}
