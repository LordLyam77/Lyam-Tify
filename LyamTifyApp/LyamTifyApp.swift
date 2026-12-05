import SwiftUI

@main
struct LyamTifyApp: App {
    @StateObject private var player = AudioPlayerManager.shared
    @StateObject private var spotify = SpotifyAuthService.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(player)
                .environmentObject(spotify)
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var player: AudioPlayerManager
    @EnvironmentObject var spotify: SpotifyAuthService
    @State private var selectedTab: LFTab = .home
    @State private var showNowPlaying = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TwilightBackgroundView()

            Group {
                switch selectedTab {
                case .home:
                    HomeView(selectedTab: $selectedTab)
                case .search:
                    SearchView()
                case .library:
                    LibraryView()
                case .brand:
                    BrandSettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 10) {
                MiniPlayerView {
                    showNowPlaying = true
                }
                FloatingTabBarView(selectedTab: $selectedTab)
            }
            .padding(.bottom, 6)
        }
        .fullScreenCover(isPresented: $showNowPlaying) {
            NowPlayingView()
                .environmentObject(player)
        }
    }
}
