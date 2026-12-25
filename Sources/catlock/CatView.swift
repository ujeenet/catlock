import AVFoundation
import AppKit

/// Loops the cat animation. Stays empty if the video is missing.
final class CatView: NSView {
    private let player = AVQueuePlayer()
    private let playerLayer: AVPlayerLayer
    private var looper: AVPlayerLooper?

    /// True once a frame of the cat is on screen.
    var isShowingCat: Bool { playerLayer.isReadyForDisplay }

    override init(frame: NSRect) {
        playerLayer = AVPlayerLayer(player: player)
        super.init(frame: frame)
        playerLayer.videoGravity = .resizeAspectFill
        layer = playerLayer
        wantsLayer = true
        player.isMuted = true
        player.preventsDisplaySleepDuringVideoPlayback = false
        if let video = resources(withExtension: "mp4", sourceFolder: "Animation").first {
            looper = AVPlayerLooper(player: player, templateItem: AVPlayerItem(url: video))
        }
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    func play() { player.play() }
    func pause() { player.pause() }
}
