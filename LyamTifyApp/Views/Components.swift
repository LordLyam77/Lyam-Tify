import SwiftUI

struct LFArtworkView: View {
    let urlString: String?
    let accentHex: String
    var size: CGFloat = 52
    var cornerRadius: CGFloat = 12
    var showLogoFallback: Bool = false

    var body: some View {
        Group {
            if let urlString, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        fallbackView
                    }
                }
            } else {
                fallbackView
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8)
        }
    }

    private var fallbackView: some View {
        ZStack {
            if showLogoFallback, let logo = UIImage(named: "LyamTifyLogo") {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [Color(hex: accentHex), .lfBgMid, .lfBgDeep],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "waveform")
                    .font(.system(size: size * 0.34, weight: .light))
                    .foregroundColor(.lfBlushWhite.opacity(0.85))
            }
        }
    }
}

struct LFPlayCircleButton: View {
    let isPlaying: Bool
    var size: CGFloat = 58
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
                    .overlay {
                        Circle()
                            .strokeBorder(Color.lfBlushWhite.opacity(0.45), lineWidth: 1.0)
                    }
                    .shadow(color: Color.lfSecondaryAccent.opacity(0.65), radius: 16, x: 0, y: 4)

                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundColor(.white)
                    .offset(x: isPlaying ? 0 : 1.5)
            }
        }
        .buttonStyle(LFSpringButtonStyle())
    }
}

struct LFTrackRow: View {
    let track: LFTrack
    let isActive: Bool
    let isPlaying: Bool
    let isLiked: Bool
    let onPlay: () -> Void
    let onLike: () -> Void

    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 12) {
                LFArtworkView(urlString: track.artworkURL, accentHex: track.accentHex, size: 50, cornerRadius: 12)

                VStack(alignment: .leading, spacing: 3) {
                    Text(track.title)
                        .font(LFThemeFont.bodySans(size: 15, weight: .semibold))
                        .foregroundColor(isActive ? .lfSoftHighlight : .lfTextPrimary)
                        .shadow(color: isActive ? Color.lfSoftHighlight.opacity(0.6) : .clear, radius: 6)
                        .lineLimit(1)
                        .glassBodyTracking()

                    HStack(spacing: 6) {
                        if track.source == .local {
                            Text("LOCAL")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.lfBlushWhite)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.lfPrimaryAccent.opacity(0.7))
                                .clipShape(Capsule())
                        }
                        Text("\(track.artist) • \(track.album)")
                            .font(LFThemeFont.bodySans(size: 12.5))
                            .foregroundColor(.lfTextSecondary)
                            .lineLimit(1)
                            .glassBodyTracking()
                    }
                }

                Spacer(minLength: 8)

                Button(action: onLike) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(isLiked ? .lfSoftHighlight : .lfIconInactive)
                        .shadow(color: isLiked ? Color.lfSoftHighlight.opacity(0.55) : .clear, radius: 6)
                }
                .buttonStyle(LFSpringButtonStyle())

                Text(track.durationFormatted)
                    .font(LFThemeFont.bodySans(size: 12))
                    .foregroundColor(.lfTextSecondary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .liquidGlass(cornerRadius: 18, heavy: false, focusGlow: isActive)
        }
        .buttonStyle(LFSpringButtonStyle())
    }
}

struct LFPlaylistDetailView: View {
    let playlist: LFPlaylist
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var spotify: SpotifyAuthService
    @State private var tracks: [LFTrack] = []
    @State private var isLoading = false

    var body: some View {
        ZStack {
            TwilightBackgroundView()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    VStack(spacing: 12) {
                        LFArtworkView(
                            urlString: playlist.artworkURL,
                            accentHex: playlist.accentHex,
                            size: 180,
                            cornerRadius: 24,
                            showLogoFallback: !playlist.isSpotify
                        )
                        .shadow(color: Color(hex: playlist.accentHex).opacity(0.55), radius: 26, y: 10)

                        Text(playlist.name)
                            .font(LFThemeFont.headingSerif(size: 30))
                            .foregroundColor(.lfTextPrimary)
                            .multilineTextAlignment(.center)

                        Text(playlist.subtitle)
                            .font(LFThemeFont.bodySans(size: 13.5))
                            .foregroundColor(.lfTextSecondary)
                            .glassBodyTracking()

                        HStack(spacing: 16) {
                            LFPlayCircleButton(
                                isPlaying: player.isPlaying && tracks.contains(where: { $0.id == player.currentTrack?.id }),
                                size: 56
                            ) {
                                if let first = tracks.first {
                                    player.play(track: first, inQueue: tracks)
                                }
                            }

                            Button {
                                player.isShuffle.toggle()
                                if let pick = tracks.randomElement() {
                                    player.play(track: pick, inQueue: tracks)
                                }
                            } label: {
                                Label("Shuffle", systemImage: "shuffle")
                                    .font(LFThemeFont.bodySans(size: 14, weight: .semibold))
                                    .foregroundColor(.lfTextPrimary)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 12)
                                    .liquidGlass(cornerRadius: 24, heavy: false, focusGlow: player.isShuffle)
                            }
                            .buttonStyle(LFSpringButtonStyle())
                        }
                        .padding(.top, 4)
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: true)

                    if isLoading {
                        ProgressView()
                            .tint(.lfSoftHighlight)
                            .padding(30)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(tracks) { track in
                                LFTrackRow(
                                    track: track,
                                    isActive: player.currentTrack?.id == track.id,
                                    isPlaying: player.isPlaying,
                                    isLiked: player.isLiked(track),
                                    onPlay: { player.play(track: track, inQueue: tracks) },
                                    onLike: { player.toggleLike(track: track) }
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 160)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if !playlist.tracks.isEmpty {
                tracks = playlist.tracks
            } else if playlist.isSpotify {
                isLoading = true
                tracks = await spotify.fetchTracks(forPlaylist: playlist.id)
                isLoading = false
            }
        }
    }
}
