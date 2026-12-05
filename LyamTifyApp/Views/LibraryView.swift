import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var spotify: SpotifyAuthService
    @State private var selectedFilter = "All"
    @State private var showImporter = false

    private let filters = ["All", "Playlists", "Liked", "Local Files"]

    private var likedPool: [LFTrack] {
        let all = player.localTracks + spotify.likedTracks + spotify.recentTracks + LFSeedCatalog.demoTracks
        var seen = Set<String>()
        return all.filter { track in
            guard !seen.contains(track.id) else { return false }
            seen.insert(track.id)
            return player.isLiked(track) || spotify.likedTracks.contains(where: { $0.id == track.id })
        }
    }

    private var playlists: [LFPlaylist] {
        spotify.playlists.isEmpty ? LFSeedCatalog.demoPlaylists : spotify.playlists + LFSeedCatalog.demoPlaylists
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Header
                    HStack {
                        Text("Your Library")
                            .font(LFThemeFont.headingSerif(size: 32))
                            .foregroundColor(.lfTextPrimary)
                        Spacer()
                        Button {
                            showImporter = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                Text("Import")
                            }
                            .font(LFThemeFont.bodySans(size: 13, weight: .semibold))
                            .foregroundColor(.lfBlushWhite)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .liquidGlass(cornerRadius: 20, heavy: false, focusGlow: true)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }
                    .padding(14)
                    .liquidGlass(cornerRadius: 24, heavy: true)

                    // Filter chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(filters, id: \.self) { f in
                                let active = selectedFilter == f
                                Button {
                                    withAnimation(.spring(response: LFConfig.springDuration, dampingFraction: 0.78)) {
                                        selectedFilter = f
                                    }
                                } label: {
                                    Text(f)
                                        .font(LFThemeFont.bodySans(size: 13, weight: .semibold))
                                        .foregroundColor(active ? .white : .lfIconInactive)
                                        .padding(.horizontal, 15)
                                        .padding(.vertical, 8)
                                        .background {
                                            if active {
                                                Capsule().fill(Color.lfPrimaryAccent)
                                            }
                                        }
                                        .liquidGlass(cornerRadius: 20, heavy: false, focusGlow: active)
                                }
                                .buttonStyle(LFSpringButtonStyle())
                            }
                        }
                    }

                    // Liked Songs Banner Card
                    if selectedFilter == "All" || selectedFilter == "Liked" {
                        NavigationLink {
                            LFPlaylistDetailView(
                                playlist: LFPlaylist(
                                    id: "liked-songs",
                                    name: "Liked Songs",
                                    subtitle: "\(likedPool.count) saved tracks",
                                    artworkURL: nil,
                                    isSpotify: false,
                                    tracks: likedPool.isEmpty ? LFSeedCatalog.demoTracks : likedPool,
                                    accentHex: "#7B4BC2"
                                )
                            )
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 56, height: 56)
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.lfBlushWhite)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Liked Songs")
                                        .font(LFThemeFont.bodySans(size: 16, weight: .semibold))
                                        .foregroundColor(.lfTextPrimary)
                                    Text("\(likedPool.count) tracks")
                                        .font(LFThemeFont.bodySans(size: 13))
                                        .foregroundColor(.lfTextSecondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.lfIconInactive)
                            }
                            .padding(12)
                            .liquidGlass(cornerRadius: 20, heavy: false)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }

                    // Local Files
                    if selectedFilter == "All" || selectedFilter == "Local Files" {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Local Audio Files")
                                    .font(LFThemeFont.headingSerif(size: 22))
                                    .foregroundColor(.lfTextPrimary)
                                Spacer()
                                Text("\(player.localTracks.count)")
                                    .font(LFThemeFont.bodySans(size: 13))
                                    .foregroundColor(.lfSoftHighlight)
                            }

                            if player.localTracks.isEmpty {
                                Button {
                                    showImporter = true
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: "folder.badge.plus")
                                            .font(.system(size: 22))
                                            .foregroundColor(.lfSoftHighlight)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text("Import MP3 / M4A / WAV / FLAC")
                                                .font(LFThemeFont.bodySans(size: 14, weight: .semibold))
                                                .foregroundColor(.lfTextPrimary)
                                            Text("Play your own songs offline with full liquid glass UI.")
                                                .font(LFThemeFont.bodySans(size: 12))
                                                .foregroundColor(.lfTextSecondary)
                                        }
                                        Spacer()
                                    }
                                    .padding(14)
                                    .liquidGlass(cornerRadius: 18, heavy: false)
                                }
                                .buttonStyle(LFSpringButtonStyle())
                            } else {
                                LazyVStack(spacing: 10) {
                                    ForEach(player.localTracks) { track in
                                        LFTrackRow(
                                            track: track,
                                            isActive: player.currentTrack?.id == track.id,
                                            isPlaying: player.isPlaying,
                                            isLiked: player.isLiked(track),
                                            onPlay: { player.play(track: track, inQueue: player.localTracks) },
                                            onLike: { player.toggleLike(track: track) }
                                        )
                                    }
                                }
                            }
                        }
                    }

                    // Playlists
                    if selectedFilter == "All" || selectedFilter == "Playlists" {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Playlists")
                                .font(LFThemeFont.headingSerif(size: 22))
                                .foregroundColor(.lfTextPrimary)

                            LazyVStack(spacing: 10) {
                                ForEach(playlists) { pl in
                                    NavigationLink {
                                        LFPlaylistDetailView(playlist: pl)
                                    } label: {
                                        HStack(spacing: 12) {
                                            LFArtworkView(
                                                urlString: pl.artworkURL,
                                                accentHex: pl.accentHex,
                                                size: 54,
                                                cornerRadius: 12,
                                                showLogoFallback: !pl.isSpotify
                                            )
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(pl.name)
                                                    .font(LFThemeFont.bodySans(size: 15, weight: .semibold))
                                                    .foregroundColor(.lfTextPrimary)
                                                    .lineLimit(1)
                                                Text(pl.subtitle)
                                                    .font(LFThemeFont.bodySans(size: 12.5))
                                                    .foregroundColor(.lfTextSecondary)
                                                    .lineLimit(1)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 13))
                                                .foregroundColor(.lfIconInactive)
                                        }
                                        .padding(10)
                                        .liquidGlass(cornerRadius: 18, heavy: false)
                                    }
                                    .buttonStyle(LFSpringButtonStyle())
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 160)
            }
            .background(Color.clear)
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.audio, .mp3, .mpeg4Audio, .wav],
                allowsMultipleSelection: true
            ) { result in
                if case .success(let urls) = result {
                    player.importLocalAudio(urls: urls)
                }
            }
        }
    }
}
