import SwiftUI

struct NowPlayingView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @Environment(\.dismiss) private var dismiss
    @State private var isDragging = false
    @State private var dragTime: TimeInterval = 0
    @State private var pulseGlow = false
    @State private var showQueue = false

    private var track: LFTrack {
        player.currentTrack ?? LFSeedCatalog.demoTracks[0]
    }

    private var displayedTime: TimeInterval {
        isDragging ? dragTime : player.currentTime
    }

    var body: some View {
        ZStack {
            // Full-bleed blurred artwork background + 40% purple multiply tint
            TwilightBackgroundView()

            LFArtworkView(
                urlString: track.artworkURL,
                accentHex: track.accentHex,
                size: 560,
                cornerRadius: 0,
                showLogoFallback: track.artworkURL == nil
            )
            .ignoresSafeArea()
            .blur(radius: 44)
            .opacity(0.65)
            .overlay(
                Color.lfBgTopGlow
                    .opacity(LFConfig.nowPlayingMultiplyAlpha)
                    .blendMode(.multiply)
                    .ignoresSafeArea()
            )
            .overlay(
                LinearGradient(
                    colors: [Color.lfBgDeep.opacity(0.25), Color.lfBgDeep.opacity(0.75)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )

            VStack(spacing: 22) {
                // Top glass handle & bar
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.lfIconInactive)
                            .frame(width: 38, height: 38)
                            .liquidGlass(cornerRadius: 19, heavy: false)
                    }
                    .buttonStyle(LFSpringButtonStyle())

                    Spacer()

                    VStack(spacing: 2) {
                        Text("PLAYING FROM")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.lfTextSecondary)
                            .tracking(1.3)
                        Text(track.album)
                            .font(LFThemeFont.bodySans(size: 13, weight: .semibold))
                            .foregroundColor(.lfTextPrimary)
                            .lineLimit(1)
                    }

                    Spacer()

                    Button {
                        showQueue = true
                    } label: {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.lfIconInactive)
                            .frame(width: 38, height: 38)
                            .liquidGlass(cornerRadius: 19, heavy: false)
                    }
                    .buttonStyle(LFSpringButtonStyle())
                }
                .padding(.top, 10)

                Spacer(minLength: 4)

                // Large continuous-corner album artwork with bloom shadow
                LFArtworkView(
                    urlString: track.artworkURL,
                    accentHex: track.accentHex,
                    size: 295,
                    cornerRadius: 26,
                    showLogoFallback: track.artworkURL == nil
                )
                .shadow(color: Color(hex: track.accentHex).opacity(0.60), radius: 34, y: 14)
                .scaleEffect(player.isPlaying ? 1.0 : 0.94)
                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: player.isPlaying)

                Spacer(minLength: 4)

                // Track title (with subtle glow pulse) + Artist + Heart
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(track.title)
                            .font(LFThemeFont.headingSerif(size: 27))
                            .foregroundColor(.lfTextPrimary)
                            .shadow(
                                color: Color.lfSoftHighlight.opacity(player.isPlaying && pulseGlow ? 0.65 : 0.20),
                                radius: player.isPlaying && pulseGlow ? 12 : 4
                            )
                            .lineLimit(1)

                        Text(track.artist)
                            .font(LFThemeFont.bodySans(size: 15, weight: .medium))
                            .foregroundColor(.lfTextSecondary)
                            .lineLimit(1)
                            .glassBodyTracking()
                    }

                    Spacer()

                    Button {
                        player.toggleLike(track: track)
                    } label: {
                        let liked = player.isLiked(track)
                        Image(systemName: liked ? "heart.fill" : "heart")
                            .font(.system(size: 22))
                            .foregroundColor(liked ? .lfSoftHighlight : .lfIconInactive)
                            .shadow(color: liked ? Color.lfSoftHighlight.opacity(0.65) : .clear, radius: 8)
                            .padding(10)
                            .liquidGlass(cornerRadius: 22, heavy: false, focusGlow: liked)
                    }
                    .buttonStyle(LFSpringButtonStyle())
                }

                // Scrubber bar (lavender fill + glowing blush thumb)
                VStack(spacing: 8) {
                    GeometryReader { geo in
                        let w = max(1, geo.size.width)
                        let pct = player.duration > 0 ? min(1, max(0, displayedTime / player.duration)) : 0
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.20))
                                .frame(height: 5)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.lfSecondaryAccent, .lfSoftHighlight, .lfBlushWhite],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(6, w * pct), height: 5)
                                .shadow(color: Color.lfSoftHighlight.opacity(0.6), radius: 6)

                            Circle()
                                .fill(Color.lfBlushWhite)
                                .frame(width: isDragging ? 18 : 14, height: isDragging ? 18 : 14)
                                .shadow(color: Color.lfSoftHighlight.opacity(0.9), radius: 8)
                                .offset(x: max(0, min(w - 14, w * pct - 7)))
                        }
                        .frame(height: 24)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { val in
                                    isDragging = true
                                    let ratio = min(1, max(0, val.location.x / w))
                                    dragTime = ratio * player.duration
                                }
                                .onEnded { val in
                                    let ratio = min(1, max(0, val.location.x / w))
                                    player.seek(to: ratio * player.duration)
                                    isDragging = false
                                }
                        )
                    }
                    .frame(height: 24)

                    HStack {
                        Text(formatTime(displayedTime))
                        Spacer()
                        Text(formatTime(player.duration))
                    }
                    .font(LFThemeFont.bodySans(size: 11.5, weight: .medium))
                    .foregroundColor(.lfTextSecondary)
                    .monospacedDigit()
                }

                // Transport Controls
                HStack(spacing: 24) {
                    Button {
                        player.isShuffle.toggle()
                    } label: {
                        Image(systemName: "shuffle")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(player.isShuffle ? .lfSoftHighlight : .lfIconInactive)
                            .shadow(color: player.isShuffle ? Color.lfSoftHighlight.opacity(0.6) : .clear, radius: 6)
                    }
                    .buttonStyle(LFSpringButtonStyle())

                    Button {
                        player.previous()
                    } label: {
                        Image(systemName: "backward.end.fill")
                            .font(.system(size: 26))
                            .foregroundColor(.lfTextPrimary)
                    }
                    .buttonStyle(LFSpringButtonStyle())

                    LFPlayCircleButton(isPlaying: player.isPlaying, size: 70) {
                        player.togglePlayPause()
                    }

                    Button {
                        player.next()
                    } label: {
                        Image(systemName: "forward.end.fill")
                            .font(.system(size: 26))
                            .foregroundColor(.lfTextPrimary)
                    }
                    .buttonStyle(LFSpringButtonStyle())

                    Button {
                        player.isRepeat.toggle()
                    } label: {
                        Image(systemName: "repeat")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(player.isRepeat ? .lfSoftHighlight : .lfIconInactive)
                            .shadow(color: player.isRepeat ? Color.lfSoftHighlight.opacity(0.6) : .clear, radius: 6)
                    }
                    .buttonStyle(LFSpringButtonStyle())
                }
                .padding(.vertical, 6)

                if let note = player.playbackNote {
                    Text(note)
                        .font(LFThemeFont.bodySans(size: 11.5))
                        .foregroundColor(.lfSoftHighlight)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .liquidGlass(cornerRadius: 14, heavy: false)
                }

                Spacer(minLength: 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 16)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulseGlow = true
            }
        }
        .sheet(isPresented: $showQueue) {
            queueSheet
        }
    }

    private var queueSheet: some View {
        ZStack {
            TwilightBackgroundView()
            VStack(alignment: .leading, spacing: 14) {
                Text("Up Next")
                    .font(LFThemeFont.headingSerif(size: 26))
                    .foregroundColor(.lfTextPrimary)
                    .padding(.top, 18)

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(player.queue) { item in
                            LFTrackRow(
                                track: item,
                                isActive: player.currentTrack?.id == item.id,
                                isPlaying: player.isPlaying,
                                isLiked: player.isLiked(item),
                                onPlay: { player.play(track: item) },
                                onLike: { player.toggleLike(track: item) }
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .presentationDetents([.medium, .large])
    }

    private func formatTime(_ sec: TimeInterval) -> String {
        let s = max(0, Int(sec))
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
