import SwiftUI

struct HomeView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var spotify: SpotifyAuthService
    @Binding var selectedTab: LFTab
    @State private var selectedChip = "All"

    private let chips = ["All", "Music", "Playlists", "Local"]

    private var allPlaylists: [LFPlaylist] {
        spotify.playlists.isEmpty ? LFSeedCatalog.demoPlaylists : spotify.playlists + LFSeedCatalog.demoPlaylists
    }

    private var featuredTracks: [LFTrack] {
        if !spotify.recentTracks.isEmpty { return spotify.recentTracks }
        if !spotify.likedTracks.isEmpty { return spotify.likedTracks }
        return player.localTracks + LFSeedCatalog.demoTracks
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Transparent glass header + Logo + Filter Chips
                    headerSection

                    if selectedChip == "All" || selectedChip == "Playlists" {
                        shortcutsGrid
                    }

                    if selectedChip != "Local" {
                        featuredReleaseCard
                    }

                    // Jump Back In shelf
                    shelfSection(
                        title: spotify.isConnected ? "Recently Played" : "Twilight Rotation",
                        tracks: featuredTracks
                    )

                    if !player.localTracks.isEmpty && (selectedChip == "All" || selectedChip == "Local") {
                        shelfSection(title: "Imported Local Audio", tracks: player.localTracks)
                    }

                    // Playlists shelf
                    if selectedChip == "All" || selectedChip == "Playlists" {
                        playlistShelf
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 160)
            }
            .background(Color.clear)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Button {
                    selectedTab = .brand
                } label: {
                    Group {
                        if let logo = UIImage(named: "LyamTifyLogo") {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Color.lfPrimaryAccent
                        }
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(Color.lfSoftHighlight.opacity(0.65), lineWidth: 1.2))
                    .shadow(color: Color.lfSoftHighlight.opacity(0.35), radius: 8)
                }
                .buttonStyle(LFSpringButtonStyle())

                VStack(alignment: .leading, spacing: 1) {
                    Text(LFConfig.appName)
                        .font(LFThemeFont.headingSerif(size: 28))
                        .foregroundColor(.lfTextPrimary)
                    Text(spotify.profile?.displayName ?? "Twilight Liquid Glass")
                        .font(LFThemeFont.bodySans(size: 12, weight: .medium))
                        .foregroundColor(.lfTextSecondary)
                        .glassBodyTracking()
                }

                Spacer()

                if !spotify.isConnected {
                    Button {
                        selectedTab = .brand
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "link")
                                .font(.system(size: 12, weight: .semibold))
                            Text("Connect")
                                .font(LFThemeFont.bodySans(size: 12, weight: .semibold))
                        }
                        .foregroundColor(.lfBlushWhite)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .liquidGlass(cornerRadius: 18, heavy: false, focusGlow: true)
                    }
                    .buttonStyle(LFSpringButtonStyle())
                }
            }

            // Glass filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(chips, id: \.self) { chip in
                        let active = selectedChip == chip
                        Button {
                            withAnimation(.spring(response: LFConfig.springDuration, dampingFraction: 0.78)) {
                                selectedChip = chip
                            }
                        } label: {
                            Text(chip)
                                .font(LFThemeFont.bodySans(size: 13.5, weight: .semibold))
                                .foregroundColor(active ? .white : .lfIconInactive)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background {
                                    if active {
                                        Capsule()
                                            .fill(
                                                LinearGradient(
                                                    colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .shadow(color: Color.lfPrimaryAccent.opacity(0.6), radius: 10)
                                    }
                                }
                                .liquidGlass(cornerRadius: 20, heavy: false, focusGlow: active)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }
                }
            }
        }
        .padding(14)
        .liquidGlass(cornerRadius: 24, heavy: true)
    }

    private var shortcutsGrid: some View {
        let items = Array(allPlaylists.prefix(6))
        return LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(items) { playlist in
                NavigationLink {
                    LFPlaylistDetailView(playlist: playlist)
                } label: {
                    HStack(spacing: 10) {
                        LFArtworkView(
                            urlString: playlist.artworkURL,
                            accentHex: playlist.accentHex,
                            size: 48,
                            cornerRadius: 12,
                            showLogoFallback: playlist.id == "pl-1"
                        )
                        Text(playlist.name)
                            .font(LFThemeFont.bodySans(size: 13, weight: .semibold))
                            .foregroundColor(.lfTextPrimary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .glassBodyTracking()
                        Spacer(minLength: 4)
                    }
                    .padding(6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .liquidGlass(cornerRadius: 16, heavy: false)
                }
                .buttonStyle(LFSpringButtonStyle())
            }
        }
    }

    private var featuredReleaseCard: some View {
        let hero = (spotify.newReleases.first ?? featuredTracks.first) ?? LFSeedCatalog.demoTracks[0]
        return VStack(alignment: .leading, spacing: 12) {
            Text("Ethereal Spotlight")
                .font(LFThemeFont.headingSerif(size: 24))
                .foregroundColor(.lfTextPrimary)

            HStack(spacing: 14) {
                LFArtworkView(
                    urlString: hero.artworkURL,
                    accentHex: hero.accentHex,
                    size: 96,
                    cornerRadius: 18,
                    showLogoFallback: hero.artworkURL == nil
                )

                VStack(alignment: .leading, spacing: 5) {
                    Text(hero.album.uppercased())
                        .font(LFThemeFont.bodySans(size: 10.5, weight: .bold))
                        .foregroundColor(.lfSoftHighlight)
                        .tracking(1.0)

                    Text(hero.title)
                        .font(LFThemeFont.headingSerif(size: 21))
                        .foregroundColor(.lfTextPrimary)
                        .lineLimit(2)

                    Text(hero.artist)
                        .font(LFThemeFont.bodySans(size: 13))
                        .foregroundColor(.lfTextSecondary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    HStack {
                        Button {
                            player.toggleLike(track: hero)
                        } label: {
                            Image(systemName: player.isLiked(hero) ? "heart.fill" : "heart")
                                .font(.system(size: 18))
                                .foregroundColor(player.isLiked(hero) ? .lfSoftHighlight : .lfIconInactive)
                        }
                        .buttonStyle(LFSpringButtonStyle())

                        Spacer()

                        LFPlayCircleButton(
                            isPlaying: player.isPlaying && player.currentTrack?.id == hero.id,
                            size: 42
                        ) {
                            if player.currentTrack?.id == hero.id {
                                player.togglePlayPause()
                            } else {
                                player.play(track: hero, inQueue: featuredTracks)
                            }
                        }
                    }
                }
            }
            .padding(14)
            .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: true)
        }
    }

    private func shelfSection(title: String, tracks: [LFTrack]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(LFThemeFont.headingSerif(size: 24))
                .foregroundColor(.lfTextPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(tracks) { track in
                        Button {
                            player.play(track: track, inQueue: tracks)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                LFArtworkView(
                                    urlString: track.artworkURL,
                                    accentHex: track.accentHex,
                                    size: 136,
                                    cornerRadius: 18
                                )
                                Text(track.title)
                                    .font(LFThemeFont.bodySans(size: 13.5, weight: .semibold))
                                    .foregroundColor(player.currentTrack?.id == track.id ? .lfSoftHighlight : .lfTextPrimary)
                                    .lineLimit(1)
                                    .glassBodyTracking()
                                Text(track.artist)
                                    .font(LFThemeFont.bodySans(size: 12))
                                    .foregroundColor(.lfTextSecondary)
                                    .lineLimit(1)
                            }
                            .frame(width: 136)
                            .padding(10)
                            .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: false, focusGlow: player.currentTrack?.id == track.id)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }
                }
            }
        }
    }

    private var playlistShelf: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Made For Twilight")
                .font(LFThemeFont.headingSerif(size: 24))
                .foregroundColor(.lfTextPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(allPlaylists) { playlist in
                        NavigationLink {
                            LFPlaylistDetailView(playlist: playlist)
                        } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                LFArtworkView(
                                    urlString: playlist.artworkURL,
                                    accentHex: playlist.accentHex,
                                    size: 136,
                                    cornerRadius: 18,
                                    showLogoFallback: !playlist.isSpotify
                                )
                                Text(playlist.name)
                                    .font(LFThemeFont.bodySans(size: 13.5, weight: .semibold))
                                    .foregroundColor(.lfTextPrimary)
                                    .lineLimit(1)
                                Text(playlist.subtitle)
                                    .font(LFThemeFont.bodySans(size: 11.5))
                                    .foregroundColor(.lfTextSecondary)
                                    .lineLimit(1)
                            }
                            .frame(width: 136)
                            .padding(10)
                            .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: false)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }
                }
            }
        }
    }
}
