import SwiftUI

struct MiniPlayerView: View {
    @EnvironmentObject var player: AudioPlayerManager
    let onTap: () -> Void

    var body: some View {
        if let track = player.currentTrack {
            Button(action: onTap) {
                VStack(spacing: 0) {
                    HStack(spacing: 11) {
                        LFArtworkView(
                            urlString: track.artworkURL,
                            accentHex: track.accentHex,
                            size: 42,
                            cornerRadius: 10,
                            showLogoFallback: track.artworkURL == nil
                        )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(track.title)
                                .font(LFThemeFont.bodySans(size: 14, weight: .semibold))
                                .foregroundColor(.lfTextPrimary)
                                .lineLimit(1)
                                .glassBodyTracking()

                            Text(track.artist)
                                .font(LFThemeFont.bodySans(size: 12))
                                .foregroundColor(.lfTextSecondary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 6)

                        Button {
                            player.toggleLike(track: track)
                        } label: {
                            let liked = player.isLiked(track)
                            Image(systemName: liked ? "heart.fill" : "heart")
                                .font(.system(size: 17))
                                .foregroundColor(liked ? .lfSoftHighlight : .lfIconInactive)
                        }
                        .buttonStyle(LFSpringButtonStyle())

                        Button {
                            player.togglePlayPause()
                        } label: {
                            Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.lfBlushWhite)
                                .frame(width: 34, height: 34)
                                .background(
                                    Circle().fill(
                                        LinearGradient(
                                            colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                )
                                .shadow(color: Color.lfSecondaryAccent.opacity(0.55), radius: 8)
                        }
                        .buttonStyle(LFSpringButtonStyle())
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)

                    // Tinted lavender progress line neatly tucked inside bottom edge
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Color.white.opacity(0.14))
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.lfSecondaryAccent, .lfSoftHighlight, .lfBlushWhite],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(0, geo.size.width * player.progress))
                                .shadow(color: Color.lfSoftHighlight.opacity(0.75), radius: 4)
                        }
                    }
                    .frame(height: 2.5)
                    .padding(.horizontal, 12)
                }
                .clipShape(RoundedRectangle(cornerRadius: LFConfig.miniPlayerCornerRadius, style: .continuous))
                .liquidGlass(cornerRadius: LFConfig.miniPlayerCornerRadius, heavy: true)
            }
            .buttonStyle(LFSpringButtonStyle())
            .padding(.horizontal, 14)
        }
    }
}
