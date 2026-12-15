import AVFoundation
import SwiftUI

struct LaunchSplashView: View {
    var onComplete: () -> Void

    var body: some View {
        LaunchVideoSurface(onComplete: onComplete)
            .ignoresSafeArea()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Logbook is opening")
            .accessibilityIdentifier("logbook-launch-animation")
            .task {
                // A missing, stalled or interrupted asset must never lock launch.
                try? await Task.sleep(for: .seconds(9))
                guard !Task.isCancelled else { return }
                onComplete()
            }
    }
}

private final class LaunchPlayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

private struct LaunchVideoSurface: UIViewRepresentable {
    let onComplete: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onComplete: onComplete) }

    func makeUIView(context: Context) -> LaunchPlayerView {
        let view = LaunchPlayerView()
        view.backgroundColor = UIColor(red: 0.02, green: 0.03, blue: 0.04, alpha: 1)
        view.playerLayer.videoGravity = .resizeAspectFill
        guard let url = Bundle.main.url(forResource: "LogbookLaunch", withExtension: "mp4") else {
            DispatchQueue.main.async(execute: onComplete)
            return view
        }
        // Ambient is nonexclusive and mixes automatically; never activate an
        // exclusive playback session for this visual-only splash.
        do { try LaunchAudioPolicy.configure() }
        catch { DispatchQueue.main.async(execute: onComplete); return view }
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        view.playerLayer.player = player
        context.coordinator.player = player
        context.coordinator.observe(item)
        player.play()
        return view
    }

    func updateUIView(_ uiView: LaunchPlayerView, context: Context) {}

    static func dismantleUIView(_ uiView: LaunchPlayerView, coordinator: Coordinator) {
        coordinator.player?.pause()
        uiView.playerLayer.player = nil
        coordinator.stopObserving()
    }

    final class Coordinator {
        var player: AVPlayer?
        private let onComplete: () -> Void
        private var tokens: [NSObjectProtocol] = []
        private var status: NSKeyValueObservation?

        init(onComplete: @escaping () -> Void) { self.onComplete = onComplete }

        func observe(_ item: AVPlayerItem) {
            for name in [AVPlayerItem.didPlayToEndTimeNotification, AVPlayerItem.failedToPlayToEndTimeNotification] {
                tokens.append(NotificationCenter.default.addObserver(forName: name, object: item, queue: .main) { [weak self] _ in
                    self?.onComplete()
                })
            }
            status = item.observe(\.status, options: [.initial, .new]) { [weak self] item, _ in
                if item.status == .failed {
                    DispatchQueue.main.async { self?.onComplete() }
                }
            }
        }

        func stopObserving() {
            tokens.forEach(NotificationCenter.default.removeObserver)
            tokens.removeAll()
            status = nil
        }

        deinit { stopObserving() }
    }
}

/// Ambient implicitly mixes with other apps and does not duck spoken audio.
@MainActor
enum LaunchAudioPolicy {
    static func configure() throws {
        #if DEBUG
        ExternalAudioObservation.shared.beginIfRequested()
        #endif
        try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
    }
}

#if DEBUG
/// Opt-in observations only; never starts, pauses or modifies external playback.
@MainActor
final class ExternalAudioObservation: ObservableObject {
    static let shared = ExternalAudioObservation()
    @Published var beganPlaying: Bool?
    @Published var total = 0
    @Published var playing = 0
    private var task: Task<Void, Never>?
    func beginIfRequested() {
        guard ProcessInfo.processInfo.arguments.contains("--ui-testing"), ProcessInfo.processInfo.arguments.contains("--qa-external-audio"), beganPlaying == nil else { return }
        beganPlaying = AVAudioSession.sharedInstance().isOtherAudioPlaying
        task = Task {
            for _ in 0..<240 {
                total += 1
                if AVAudioSession.sharedInstance().isOtherAudioPlaying { playing += 1 }
                try? await Task.sleep(for: .milliseconds(250))
                if Task.isCancelled { return }
            }
        }
    }
}
struct ExternalAudioObservationView: View {
    @ObservedObject private var observation = ExternalAudioObservation.shared
    var body: some View {
        Text("Audio verification")
            .font(.caption2).accessibilityIdentifier("external-audio-observation")
            .accessibilityValue("\(observation.beganPlaying == true ? "playing" : "absent")|\(observation.playing)|\(observation.total)")
    }
}
#endif
