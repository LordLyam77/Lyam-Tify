import Foundation
import AVFoundation
import MediaPlayer
import Combine

@MainActor
final class AudioPlayerManager: ObservableObject {
    static let shared = AudioPlayerManager()

    @Published var currentTrack: LFTrack?
    @Published var queue: [LFTrack] = []
    @Published var localTracks: [LFTrack] = []
    @Published var likedIDs: Set<String> = []
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 180
    @Published var isShuffle = false
    @Published var isRepeat = false
    @Published var playbackNote: String?

    private var avPlayer: AVPlayer?
    private var timeObserver: Any?
    private var synthTimer: Timer?

    // Ambient Twilight Synth (used for curated offline demo tracks when no MP3/preview URL exists)
    private var audioEngine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var synthPhaseA: Double = 0
    private var synthPhaseB: Double = 0
    private var synthFreq: Double = 220.0
    private var synthAmp: Float = 0.0

    private let likedKey = "lf_liked_track_ids"
    private let localMetaKey = "lf_local_tracks_v1"

    var progress: Double {
        guard duration > 0 else { return 0 }
        return min(1.0, max(0.0, currentTime / duration))
    }

    init() {
        if let savedLikes = UserDefaults.standard.array(forKey: likedKey) as? [String] {
            likedIDs = Set(savedLikes)
        }
        loadLocalTracks()
        configureAudioSession()
        configureRemoteCommands()

        if let first = LFSeedCatalog.demoTracks.first {
            currentTrack = first
            duration = first.duration
            queue = LFSeedCatalog.demoTracks
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {}
    }

    private func configureRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }
        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }
        center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.next() }
            return .success
        }
        center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.previous() }
            return .success
        }
        center.changePlaybackPositionCommand.addTarget { [weak self] event in
            if let posEvent = event as? MPChangePlaybackPositionCommandEvent {
                Task { @MainActor in self?.seek(to: posEvent.positionTime) }
            }
            return .success
        }
    }

    private func updateLockScreenInfo() {
        guard let track = currentTrack else { return }
        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentTime,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0
        ]
        if let logo = UIImage(named: "LyamTifyLogo") {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(boundsSize: logo.size) { _ in logo }
        }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    // MARK: - Playback Control
    func play(track: LFTrack, inQueue newQueue: [LFTrack]? = nil) {
        stopAllEngines()
        if let newQueue, !newQueue.isEmpty {
            queue = newQueue
        } else if !queue.contains(where: { $0.id == track.id }) {
            queue.append(track)
        }

        currentTrack = track
        currentTime = 0
        duration = max(1, track.duration)
        playbackNote = nil

        switch track.source {
        case .local:
            if let fileName = track.audioURL {
                let url = Self.localAudioDirectory.appendingPathComponent(fileName)
                startAVPlayer(url: url)
            }
        case .spotify:
            if let preview = track.audioURL, let url = URL(string: preview) {
                startAVPlayer(url: url)
                playbackNote = "Playing Spotify 30s preview"
            } else {
                startAmbientSynth(freq: track.synthBaseFreq)
                playbackNote = "No preview URL — controlling Spotify Connect"
            }
            if let uri = track.spotifyURI {
                Task { await SpotifyAuthService.shared.remotePlay(uri: uri) }
            }
        case .ambientDemo:
            startAmbientSynth(freq: track.synthBaseFreq)
        }

        isPlaying = true
        updateLockScreenInfo()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func pause() {
        isPlaying = false
        avPlayer?.pause()
        synthAmp = 0.0
        synthTimer?.invalidate()
        synthTimer = nil
        if currentTrack?.source == .spotify {
            Task { await SpotifyAuthService.shared.remoteCommand("PUT", endpoint: "pause") }
        }
        updateLockScreenInfo()
    }

    func resume() {
        guard let track = currentTrack else { return }
        if avPlayer != nil {
            avPlayer?.play()
            isPlaying = true
        } else if audioEngine != nil {
            synthAmp = 0.08
            startSynthProgressTimer()
            isPlaying = true
        } else {
            play(track: track)
        }
        if track.source == .spotify {
            Task { await SpotifyAuthService.shared.remoteCommand("PUT", endpoint: "play") }
        }
        updateLockScreenInfo()
    }

    func next() {
        guard !queue.isEmpty else { return }
        if isShuffle, queue.count > 1 {
            let candidates = queue.filter { $0.id != currentTrack?.id }
            if let pick = candidates.randomElement() {
                play(track: pick)
                return
            }
        }
        if let current = currentTrack, let idx = queue.firstIndex(where: { $0.id == current.id }) {
            let nextIdx = (idx + 1) % queue.count
            play(track: queue[nextIdx])
        } else if let first = queue.first {
            play(track: first)
        }
    }

    func previous() {
        if currentTime > 3.0 {
            seek(to: 0)
            return
        }
        guard !queue.isEmpty else { return }
        if let current = currentTrack, let idx = queue.firstIndex(where: { $0.id == current.id }) {
            let prevIdx = (idx - 1 + queue.count) % queue.count
            play(track: queue[prevIdx])
        }
    }

    func seek(to time: TimeInterval) {
        let clamped = min(duration, max(0, time))
        currentTime = clamped
        if let avPlayer {
            avPlayer.seek(to: CMTime(seconds: clamped, preferredTimescale: 600))
        }
        updateLockScreenInfo()
    }

    func toggleLike(track: LFTrack) {
        let willLike = !likedIDs.contains(track.id)
        if willLike {
            likedIDs.insert(track.id)
        } else {
            likedIDs.remove(track.id)
        }
        UserDefaults.standard.set(Array(likedIDs), forKey: likedKey)

        if track.source == .spotify {
            Task { await SpotifyAuthService.shared.toggleSpotifySaved(trackID: track.id, save: willLike) }
        }
    }

    func isLiked(_ track: LFTrack) -> Bool {
        likedIDs.contains(track.id)
    }

    // MARK: - AVPlayer & Ambient Synth Engines
    private func startAVPlayer(url: URL) {
        let item = AVPlayerItem(url: url)
        let player = AVPlayer(playerItem: item)
        self.avPlayer = player

        let interval = CMTime(seconds: 0.25, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor in
                guard let self else { return }
                self.currentTime = time.seconds
                if let itemDur = player.currentItem?.duration.seconds, itemDur.isFinite, itemDur > 0 {
                    self.duration = itemDur
                }
                if self.currentTime >= self.duration - 0.3 {
                    if self.isRepeat {
                        self.seek(to: 0)
                        self.avPlayer?.play()
                    } else {
                        self.next()
                    }
                }
            }
        }
        player.play()
    }

    private func startAmbientSynth(freq: Double) {
        synthFreq = freq
        synthAmp = 0.07
        let engine = AVAudioEngine()
        let format = engine.outputNode.outputFormat(forBus: 0)
        let sampleRate = format.sampleRate > 0 ? format.sampleRate : 44100.0

        let node = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)
            let fA = self.synthFreq
            let fB = self.synthFreq * 1.498 // Fifth interval
            let amp = self.synthAmp
            for frame in 0..<Int(frameCount) {
                let sA = sin(2.0 * .pi * self.synthPhaseA)
                let sB = sin(2.0 * .pi * self.synthPhaseB) * 0.55
                let sample = Float((sA + sB) * 0.5) * amp
                self.synthPhaseA += fA / sampleRate
                self.synthPhaseB += fB / sampleRate
                if self.synthPhaseA > 1.0 { self.synthPhaseA -= 1.0 }
                if self.synthPhaseB > 1.0 { self.synthPhaseB -= 1.0 }
                for buf in ablPointer {
                    let ptr = buf.mData?.assumingMemoryBound(to: Float.self)
                    ptr?[frame] = sample
                }
            }
            return noErr
        }

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)
        try? engine.start()
        self.audioEngine = engine
        self.sourceNode = node
        startSynthProgressTimer()
    }

    private func startSynthProgressTimer() {
        synthTimer?.invalidate()
        synthTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, self.isPlaying else { return }
                self.currentTime += 0.25
                if self.currentTime >= self.duration {
                    if self.isRepeat {
                        self.currentTime = 0
                    } else {
                        self.next()
                    }
                }
            }
        }
    }

    private func stopAllEngines() {
        if let observer = timeObserver, let avPlayer {
            avPlayer.removeTimeObserver(observer)
        }
        timeObserver = nil
        avPlayer?.pause()
        avPlayer = nil

        synthTimer?.invalidate()
        synthTimer = nil
        audioEngine?.stop()
        audioEngine = nil
        sourceNode = nil
    }

    // MARK: - Local Audio Importer (Files app)
    static var localAudioDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("LocalAudio", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func importLocalAudio(urls: [URL]) {
        for url in urls {
            let secured = url.startAccessingSecurityScopedResource()
            defer { if secured { url.stopAccessingSecurityScopedResource() } }

            let filename = "\(UUID().uuidString.prefix(8))_\(url.lastPathComponent)"
            let dest = Self.localAudioDirectory.appendingPathComponent(filename)
            do {
                try FileManager.default.copyItem(at: url, to: dest)
                let asset = AVURLAsset(url: dest)
                let dur = CMTimeGetSeconds(asset.duration)
                let title = url.deletingPathExtension().lastPathComponent
                let track = LFTrack(
                    id: "local-\(UUID().uuidString)",
                    title: title,
                    artist: "Local Audio",
                    album: "Imported Files",
                    duration: dur.isFinite && dur > 0 ? dur : 180,
                    artworkURL: nil,
                    audioURL: filename,
                    spotifyURI: nil,
                    source: .local,
                    accentHex: "#CDB4F0"
                )
                localTracks.insert(track, at: 0)
            } catch {}
        }
        saveLocalTracks()
    }

    private func saveLocalTracks() {
        if let data = try? JSONEncoder().encode(localTracks) {
            UserDefaults.standard.set(data, forKey: localMetaKey)
        }
    }

    private func loadLocalTracks() {
        if let data = UserDefaults.standard.data(forKey: localMetaKey),
           let decoded = try? JSONDecoder().decode([LFTrack].self, from: data) {
            localTracks = decoded
        }
    }
}
