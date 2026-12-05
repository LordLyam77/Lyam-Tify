import SwiftUI

struct BrandSettingsView: View {
    @EnvironmentObject var spotify: SpotifyAuthService
    @EnvironmentObject var player: AudioPlayerManager

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    // Brand Hero Card
                    VStack(spacing: 12) {
                        if let logo = UIImage(named: "LyamTifyLogo") {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 96, height: 96)
                                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .strokeBorder(Color.lfBlushWhite.opacity(0.55), lineWidth: 1.2)
                                )
                                .shadow(color: Color.lfSecondaryAccent.opacity(0.65), radius: 22)
                        }

                        Text(LFConfig.appName)
                            .font(LFThemeFont.headingSerif(size: 32))
                            .foregroundColor(.lfTextPrimary)

                        Text("Dreamy Twilight • Liquid Glass Purple Edition")
                            .font(LFThemeFont.bodySans(size: 13))
                            .foregroundColor(.lfTextSecondary)
                            .glassBodyTracking()
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: true)

                    // Spotify Web API OAuth PKCE Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Spotify Integration")
                                .font(LFThemeFont.headingSerif(size: 22))
                                .foregroundColor(.lfTextPrimary)
                            Spacer()
                            Text(spotify.isConnected ? "CONNECTED" : "OFFLINE / LOCAL")
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundColor(spotify.isConnected ? .lfBlushWhite : .lfSoftHighlight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background((spotify.isConnected ? Color.lfPrimaryAccent : Color.white.opacity(0.12)))
                                .clipShape(Capsule())
                        }

                        if let profile = spotify.profile {
                            HStack(spacing: 12) {
                                LFArtworkView(urlString: profile.imageURL, accentHex: "#7B4BC2", size: 48, cornerRadius: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(profile.displayName)
                                        .font(LFThemeFont.bodySans(size: 15, weight: .semibold))
                                        .foregroundColor(.lfTextPrimary)
                                    Text(profile.product?.capitalized ?? "Spotify Account")
                                        .font(LFThemeFont.bodySans(size: 12.5))
                                        .foregroundColor(.lfTextSecondary)
                                }
                                Spacer()
                            }
                            .padding(10)
                            .liquidGlass(cornerRadius: 16, heavy: false)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Spotify Client ID (PKCE OAuth)")
                                .font(LFThemeFont.bodySans(size: 12, weight: .semibold))
                                .foregroundColor(.lfTextSecondary)

                            TextField("Paste Spotify Developer Client ID", text: $spotify.clientID)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .foregroundColor(.lfTextPrimary)
                                .padding(12)
                                .background(Color.white.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                                )

                            Text("Redirect URI: lyamtify://callback (add this in developer.spotify.com)")
                                .font(LFThemeFont.bodySans(size: 11))
                                .foregroundColor(.lfTextSecondary)
                        }

                        HStack(spacing: 12) {
                            if spotify.isConnected {
                                Button {
                                    Task { await spotify.refreshAllSpotifyData() }
                                } label: {
                                    Text("Sync Library")
                                        .font(LFThemeFont.bodySans(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(
                                                colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(LFSpringButtonStyle())

                                Button {
                                    spotify.signOut()
                                } label: {
                                    Text("Disconnect")
                                        .font(LFThemeFont.bodySans(size: 14, weight: .semibold))
                                        .foregroundColor(.lfBlushWhite)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .liquidGlass(cornerRadius: 24, heavy: false)
                                }
                                .buttonStyle(LFSpringButtonStyle())
                            } else {
                                Button {
                                    spotify.signIn()
                                } label: {
                                    HStack {
                                        Image(systemName: "arrow.up.right.circle.fill")
                                        Text("Connect Spotify Account")
                                    }
                                    .font(LFThemeFont.bodySans(size: 14.5, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(
                                        LinearGradient(
                                            colors: [.lfSecondaryAccent, .lfPrimaryAccent],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .clipShape(Capsule())
                                    .shadow(color: Color.lfPrimaryAccent.opacity(0.6), radius: 12)
                                }
                                .buttonStyle(LFSpringButtonStyle())
                            }
                        }

                        if let msg = spotify.statusMessage {
                            Text(msg)
                                .font(LFThemeFont.bodySans(size: 12))
                                .foregroundColor(.lfSoftHighlight)
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: true)

                    // Palette Swatches Card
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Liquid Glass Palette")
                            .font(LFThemeFont.headingSerif(size: 20))
                            .foregroundColor(.lfTextPrimary)

                        HStack(spacing: 10) {
                            swatch(color: .lfBgDeep, label: "#12081F")
                            swatch(color: .lfBgMid, label: "#2A1A4A")
                            swatch(color: .lfPrimaryAccent, label: "#7B4BC2")
                            swatch(color: .lfSecondaryAccent, label: "#A77BD6")
                            swatch(color: .lfSoftHighlight, label: "#CDB4F0")
                            swatch(color: .lfBlushWhite, label: "#F6E3EE")
                        }
                    }
                    .padding(16)
                    .liquidGlass(cornerRadius: LFConfig.cardCornerRadius, heavy: false)
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 160)
            }
            .background(Color.clear)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func swatch(color: Color, label: String) -> some View {
        VStack(spacing: 5) {
            Circle()
                .fill(color)
                .frame(width: 34, height: 34)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
            Text(label)
                .font(.system(size: 9, weight: .medium, design: .monospaced))
                .foregroundColor(.lfTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
