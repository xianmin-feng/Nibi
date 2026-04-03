import AVFoundation
import Foundation

final class AmbientPlayer {

    static let shared = AmbientPlayer()

    private var player: AVAudioPlayer?
    private var fadeTimer: Timer?
    private(set) var isFadingOut = false

    private init() {}

    func start(volume: Float = 0.5) {
        stop()
        isFadingOut = false

        guard let url = Bundle.main.url(forResource: "Meditation", withExtension: "mp3") else {
            #if DEBUG
            print("[AmbientPlayer] Meditation.mp3 not found in bundle")
            #endif
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: .mixWithOthers)
            try session.setActive(true)

            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer.numberOfLoops = -1
            audioPlayer.volume = 0
            audioPlayer.prepareToPlay()
            audioPlayer.play()

            self.player = audioPlayer
            fadeIn(to: volume, duration: 3.0)
        } catch {
            #if DEBUG
            print("[AmbientPlayer] Failed to start: \(error)")
            #endif
        }
    }

    func stop() {
        fadeTimer?.invalidate()
        fadeTimer = nil

        guard let player = player else { return }
        isFadingOut = true
        fadeOut(duration: 1.5) { [weak self] in
            player.stop()
            self?.player = nil
            self?.isFadingOut = false
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    var isPlaying: Bool {
        player?.isPlaying == true && !isFadingOut
    }

    // MARK: - Fades

    private func fadeIn(to target: Float, duration: Double) {
        fadeTimer?.invalidate()
        let steps = 50
        let interval = duration / Double(steps)
        let counter = FadeCounter()

        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] timer in
            guard let self, let player = self.player else {
                timer.invalidate()
                return
            }
            counter.step += 1
            let progress = Float(counter.step) / Float(steps)
            let curved = progress * progress
            player.volume = target * curved

            if counter.step >= steps {
                timer.invalidate()
            }
        }
    }

    private func fadeOut(duration: Double, completion: @escaping () -> Void) {
        fadeTimer?.invalidate()
        guard let player = player else {
            completion()
            return
        }

        let startVolume = player.volume
        let steps = 35
        let interval = duration / Double(steps)
        let counter = FadeCounter()

        fadeTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { timer in
            counter.step += 1
            if counter.step >= steps {
                timer.invalidate()
                completion()
            } else {
                let progress = Float(counter.step) / Float(steps)
                let curved = 1.0 - (progress * progress)
                player.volume = startVolume * curved
            }
        }
    }
}

private class FadeCounter {
    var step = 0
}
