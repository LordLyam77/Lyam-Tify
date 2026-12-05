import SwiftUI

struct SearchView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var spotify: SpotifyAuthService
    @State private var query = ""
    @FocusState private var isFocused: Bool
    @State private var searchTask: Task<Void, Never>?

    private var localPool: [LFTrack] {
        player.localTracks + spotify.likedTracks + spotify.recentTracks + LFSeedCatalog.demoTracks
    }

    private var filteredLocal: [LFTrack] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        return localPool.filter {
            $0.title.lowercased().contains(q) ||
            $0.artist.lowercased().contains(q) ||
            $0.album.lowercased().contains(q)
        }
    }

    private var combinedResults: [LFTrack] {
        var seen = Set<String>()
        var out: [LFTrack] = []
        for t in (spotify.searchResults + filteredLocal) where !seen.contains(t.id) {
            seen.insert(t.id)
            out.append(t)
        }
        return out
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Search")
                        .font(LFThemeFont.headingSerif(size: 34))
                        .foregroundColor(.lfTextPrimary)

                    // Floating Liquid Glass Search Pill with inner glow on focus
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(isFocused ? .lfSoftHighlight : .lfIconInactive)

                        TextField("Artists, tracks, or twilight vibes", text: $query)
                            .focused($isFocused)
                            .foregroundColor(.lfTextPrimary)
                            .tint(.lfSoftHighlight)
                            .submitLabel(.search)
                            .autocorrectionDisabled()

                        if !query.isEmpty {
                            Button {
                                query = ""
                                spotify.searchResults = []
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.lfTextSecondary)
                            }
                            .buttonStyle(LFSpringButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                    .liquidGlass(cornerRadius: 24, heavy: true, focusGlow: isFocused)
                    .onChange(of: query) { newValue in
                        searchTask?.cancel()
                        searchTask = Task {
                            try? await Task.sleep(nanoseconds: 350_000_000)
                            if !Task.isCancelled {
                                await spotify.searchSpotify(query: newValue)
                            }
                        }
                    }

                    if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        categoriesGrid
                    } else if combinedResults.isEmpty {
                        VStack(spacing: 10) {
                            Image(systemName: "moon.stars")
                                .font(.system(size: 36))
                                .foregroundColor(.lfSoftHighlight)
                            Text("No matching tracks")
                                .font(LFThemeFont.headingSerif(size: 22))
                                .foregroundColor(.lfTextPrimary)
                            Text(spotify.isConnected ? "Try another keyword." : "Connect Spotify in the Lyam-Tify tab to search the full Spotify catalog.")
                                .font(LFThemeFont.bodySans(size: 13))
                                .foregroundColor(.lfTextSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(28)
                        .frame(maxWidth: .infinity)
                        .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: false)
                    } else {
                        LazyVStack(spacing: 10) {
                            ForEach(combinedResults) { track in
                                LFTrackRow(
                                    track: track,
                                    isActive: player.currentTrack?.id == track.id,
                                    isPlaying: player.isPlaying,
                                    isLiked: player.isLiked(track),
                                    onPlay: { player.play(track: track, inQueue: combinedResults) },
                                    onLike: { player.toggleLike(track: track) }
                                )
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
        }
    }

    private var categoriesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Browse Vibes")
                .font(LFThemeFont.headingSerif(size: 22))
                .foregroundColor(.lfTextPrimary)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(LFSeedCatalog.categories) { cat in
                    Button {
                        query = cat.title
                        isFocused = false
                        Task { await spotify.searchSpotify(query: cat.title) }
                    } label: {
                        ZStack(alignment: .bottomLeading) {
                            LinearGradient(
                                colors: [Color(hex: cat.gradientHexA).opacity(0.65), Color(hex: cat.gradientHexB).opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .opacity(0.55)

                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(cat.title)
                                        .font(LFThemeFont.headingSerif(size: 20))
                                        .foregroundColor(.lfTextPrimary)
                                    Text(cat.subtitle)
                                        .font(LFThemeFont.bodySans(size: 11.5))
                                        .foregroundColor(.lfTextSecondary)
                                }
                                Spacer()
                                Image(systemName: cat.icon)
                                    .font(.system(size: 24))
                                    .foregroundColor(.lfBlushWhite.opacity(0.85))
                            }
                            .padding(14)
                        }
                        .frame(height: 92)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .liquidGlass(cornerRadius: 20, heavy: false)
                    }
                    .buttonStyle(LFSpringButtonStyle())
                }
            }
        }
    }
}
