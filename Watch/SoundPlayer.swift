import AVFoundation

/// Plays the optional sound effects. They follow the same rule as the
/// haptics: near the real number they're stronger than near a decoy.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()

    enum Sound: String, CaseIterable {
        case tickReal, tickDecoy, gateReal, gateDecoy, pinSet, strike, open, fail
    }

    private var players: [Sound: AVAudioPlayer] = [:]
    private var isPrepared = false

    /// Plays a sound if sounds are switched on. Ambient audio, so the
    /// silent setting and other audio are respected.
    func play(_ sound: Sound, store: ProgressStore = .shared) {
        guard store.settings.soundEnabled else { return }
        prepareIfNeeded()
        guard let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }

    private func prepareIfNeeded() {
        guard !isPrepared else { return }
        isPrepared = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for sound in Sound.allCases {
            guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            players[sound] = player
        }
    }
}
