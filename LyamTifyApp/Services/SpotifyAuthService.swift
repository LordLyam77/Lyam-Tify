import Foundation
import AuthenticationServices
import CryptoKit
import UIKit

@MainActor
final class SpotifyAuthService: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    static let shared = SpotifyAuthService()

    @Published var clientID: String {
        didSet { UserDefaults.standard.set(clientID, forKey: "lf_spotify_client_id") }
    }
    @Published var accessToken: String? {
        didSet { UserDefaults.standard.set(accessToken, forKey: "lf_spotify_access_token") }
    }
    @Published var refreshToken: String? {
        didSet { UserDefaults.standard.set(refreshToken, forKey: "lf_spotify_refresh_token") }
    }
    @Published var profile: LFSpotifyProfile?
    @Published var playlists: [LFPlaylist] = []
    @Published var likedTracks: [LFTrack] = []
    @Published var recentTracks: [LFTrack] = []
    @Published var newReleases: [LFTrack] = []
    @Published var searchResults: [LFTrack] = []
    @Published var isLoading = false
    @Published var statusMessage: String?

    private let redirectURI = "lyamtify://callback"
    private let scopes = [
        "user-read-private",
        "user-read-email",
        "user-library-read",
        "user-library-modify",
        "user-read-recently-played",
        "user-top-read",
        "playlist-read-private",
        "playlist-read-collaborative",
        "user-read-playback-state",
        "user-modify-playback-state"
    ].joined(separator: " ")

    private var codeVerifier = ""
    private var authSession: ASWebAuthenticationSession?

    var isConnected: Bool {
        guard let token = accessToken, !token.isEmpty else { return false }
        return true
    }

    override init() {
        self.clientID = UserDefaults.standard.string(forKey: "lf_spotify_client_id") ?? ""
        self.accessToken = UserDefaults.standard.string(forKey: "lf_spotify_access_token")
        self.refreshToken = UserDefaults.standard.string(forKey: "lf_spotify_refresh_token")
        super.init()
        if isConnected {
            Task { await refreshAllSpotifyData() }
        }
    }

    // MARK: - ASWebAuthenticationPresentationContextProviding
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }

    // MARK: - PKCE OAuth Flow
    func signIn() {
        let trimmedID = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty else {
            statusMessage = "Enter your Spotify Developer Client ID first."
            return
        }

        codeVerifier = generateCodeVerifier()
        let challenge = generateCodeChallenge(from: codeVerifier)

        var comps = URLComponents(string: "https://accounts.spotify.com/authorize")!
        comps.queryItems = [
            URLQueryItem(name: "client_id", value: trimmedID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "scope", value: scopes)
        ]

        guard let url = comps.url else { return }
        statusMessage = nil

        let session = ASWebAuthenticationSession(url: url, callbackURLScheme: "lyamtify") { [weak self] callbackURL, error in
            Task { @MainActor in
                guard let self else { return }
                if let error {
                    self.statusMessage = "Sign-in cancelled or failed: \(error.localizedDescription)"
                    return
                }
                guard let callbackURL,
                      let items = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?.queryItems,
                      let code = items.first(where: { $0.name == "code" })?.value else {
                    self.statusMessage = "No authorization code returned from Spotify."
                    return
                }
                await self.exchangeCodeForToken(code: code, clientID: trimmedID)
            }
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = false
        self.authSession = session
        session.start()
    }

    func signOut() {
        accessToken = nil
        refreshToken = nil
        profile = nil
        playlists = []
        likedTracks = []
        recentTracks = []
        newReleases = []
        searchResults = []
        statusMessage = "Disconnected from Spotify."
    }

    private func exchangeCodeForToken(code: String, clientID: String) async {
        isLoading = true
        defer { isLoading = false }

        var req = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var bodyComps = URLComponents()
        bodyComps.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "grant_type", value: "authorization_code"),
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "code_verifier", value: codeVerifier)
        ]
        req.httpBody = bodyComps.percentEncodedQuery?.data(using: .utf8)

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let token = json["access_token"] as? String {
                self.accessToken = token
                self.refreshToken = json["refresh_token"] as? String
                self.statusMessage = "Connected to Spotify!"
                await refreshAllSpotifyData()
            } else {
                self.statusMessage = "Token exchange failed. Check redirect URI (\(redirectURI)) in Spotify Dashboard."
            }
        } catch {
            self.statusMessage = "Network error: \(error.localizedDescription)"
        }
    }

    private func refreshAccessTokenIfNeeded() async -> Bool {
        guard let refreshToken, !refreshToken.isEmpty else { return false }
        let trimmedID = clientID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedID.isEmpty else { return false }

        var req = URLRequest(url: URL(string: "https://accounts.spotify.com/api/token")!)
        req.httpMethod = "POST"
        req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        var bodyComps = URLComponents()
        bodyComps.queryItems = [
            URLQueryItem(name: "client_id", value: trimmedID),
            URLQueryItem(name: "grant_type", value: "refresh_token"),
            URLQueryItem(name: "refresh_token", value: refreshToken)
        ]
        req.httpBody = bodyComps.percentEncodedQuery?.data(using: .utf8)

        do {
            let (data, _) = try await URLSession.shared.data(for: req)
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let token = json["access_token"] as? String {
                self.accessToken = token
                if let newRefresh = json["refresh_token"] as? String {
                    self.refreshToken = newRefresh
                }
                return true
            }
        } catch {}
        return false
    }

    // MARK: - Authenticated Request Helper
    private func apiGet(_ path: String) async -> [String: Any]? {
        guard let token = accessToken else { return nil }
        guard let url = URL(string: "https://api.spotify.com/v1\(path)") else { return nil }

        var req = URLRequest(url: url)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, http.statusCode == 401 {
                if await refreshAccessTokenIfNeeded(), let newToken = self.accessToken {
                    req.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
                    let (retryData, _) = try await URLSession.shared.data(for: req)
                    return try JSONSerialization.jsonObject(with: retryData) as? [String: Any]
                }
                return nil
            }
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch {
            return nil
        }
    }

    // MARK: - Fetch User Library, Playlists, Recently Played, Search
    func refreshAllSpotifyData() async {
        guard isConnected else { return }
        isLoading = true
        defer { isLoading = false }

        async let me = fetchProfile()
        async let pls = fetchPlaylists()
        async let likes = fetchLikedTracks()
        async let recent = fetchRecentlyPlayed()
        async let releases = fetchNewReleases()

        _ = await (me, pls, likes, recent, releases)
    }

    private func fetchProfile() async {
        guard let json = await apiGet("/me") else { return }
        let imgs = json["images"] as? [[String: Any]]
        profile = LFSpotifyProfile(
            id: json["id"] as? String ?? "",
            displayName: json["display_name"] as? String ?? "Listener",
            email: json["email"] as? String,
            product: json["product"] as? String,
            imageURL: imgs?.first?["url"] as? String
        )
    }

    private func fetchPlaylists() async {
        guard let json = await apiGet("/me/playlists?limit=25"),
              let items = json["items"] as? [[String: Any]] else { return }
        let accents = ["#7B4BC2", "#A77BD6", "#CDB4F0", "#4B2A7A", "#E8B4C8"]
        playlists = items.enumerated().compactMap { idx, item in
            guard let id = item["id"] as? String, let name = item["name"] as? String else { return nil }
            let imgs = item["images"] as? [[String: Any]]
            let owner = (item["owner"] as? [String: Any])?["display_name"] as? String ?? "Spotify"
            let total = (item["tracks"] as? [String: Any])?["total"] as? Int ?? 0
            return LFPlaylist(
                id: id,
                name: name,
                subtitle: "\(owner) • \(total) tracks",
                artworkURL: imgs?.first?["url"] as? String,
                isSpotify: true,
                tracks: [],
                accentHex: accents[idx % accents.count]
            )
        }
    }

    func fetchTracks(forPlaylist playlistID: String) async -> [LFTrack] {
        guard let json = await apiGet("/playlists/\(playlistID)/tracks?limit=50"),
              let items = json["items"] as? [[String: Any]] else { return [] }
        return items.compactMap { parseTrack($0["track"] as? [String: Any]) }
    }

    private func fetchLikedTracks() async {
        guard let json = await apiGet("/me/tracks?limit=30"),
              let items = json["items"] as? [[String: Any]] else { return }
        likedTracks = items.compactMap { parseTrack($0["track"] as? [String: Any]) }
    }

    private func fetchRecentlyPlayed() async {
        guard let json = await apiGet("/me/player/recently-played?limit=20"),
              let items = json["items"] as? [[String: Any]] else { return }
        recentTracks = items.compactMap { parseTrack($0["track"] as? [String: Any]) }
    }

    private func fetchNewReleases() async {
        guard let json = await apiGet("/browse/new-releases?limit=12"),
              let albums = (json["albums"] as? [String: Any])?["items"] as? [[String: Any]] else { return }
        newReleases = albums.compactMap { album in
            guard let id = album["id"] as? String, let name = album["name"] as? String else { return nil }
            let artists = (album["artists"] as? [[String: Any]])?.compactMap { $0["name"] as? String }.joined(separator: ", ") ?? "Artist"
            let imgs = album["images"] as? [[String: Any]]
            return LFTrack(
                id: "rel-\(id)",
                title: name,
                artist: artists,
                album: album["album_type"] as? String ?? "Release",
                duration: 180,
                artworkURL: imgs?.first?["url"] as? String,
                audioURL: nil,
                spotifyURI: album["uri"] as? String,
                source: .spotify,
                accentHex: "#7B4BC2"
            )
        }
    }

    func searchSpotify(query: String) async {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty, isConnected,
              let encoded = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let json = await apiGet("/search?q=\(encoded)&type=track&limit=25"),
              let items = (json["tracks"] as? [String: Any])?["items"] as? [[String: Any]] else {
            searchResults = []
            return
        }
        searchResults = items.compactMap { parseTrack($0) }
    }

    // MARK: - Spotify Connect Remote Playback Commands
    func remotePlay(uri: String?) async {
        guard let token = accessToken, let uri else { return }
        var req = URLRequest(url: URL(string: "https://api.spotify.com/v1/me/player/play")!)
        req.httpMethod = "PUT"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = uri.contains(":track:") ? ["uris": [uri]] : ["context_uri": uri]
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        _ = try? await URLSession.shared.data(for: req)
    }

    func remoteCommand(_ method: String, endpoint: String) async {
        guard let token = accessToken,
              let url = URL(string: "https://api.spotify.com/v1/me/player/\(endpoint)") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: req)
    }

    func toggleSpotifySaved(trackID: String, save: Bool) async {
        guard let token = accessToken,
              let url = URL(string: "https://api.spotify.com/v1/me/tracks?ids=\(trackID)") else { return }
        var req = URLRequest(url: url)
        req.httpMethod = save ? "PUT" : "DELETE"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        _ = try? await URLSession.shared.data(for: req)
    }

    // MARK: - Helpers
    private func parseTrack(_ dict: [String: Any]?) -> LFTrack? {
        guard let dict,
              let id = dict["id"] as? String,
              let name = dict["name"] as? String else { return nil }
        let artists = (dict["artists"] as? [[String: Any]])?.compactMap { $0["name"] as? String }.joined(separator: ", ") ?? "Unknown Artist"
        let albumDict = dict["album"] as? [String: Any]
        let albumName = albumDict?["name"] as? String ?? ""
        let imgs = albumDict?["images"] as? [[String: Any]]
        let durationMs = dict["duration_ms"] as? Double ?? 180_000
        return LFTrack(
            id: id,
            title: name,
            artist: artists,
            album: albumName,
            duration: durationMs / 1000.0,
            artworkURL: imgs?.first?["url"] as? String,
            audioURL: dict["preview_url"] as? String,
            spotifyURI: dict["uri"] as? String,
            source: .spotify,
            accentHex: "#A77BD6"
        )
    }

    private func generateCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 64)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private func generateCodeChallenge(from verifier: String) -> String {
        let digest = SHA256.hash(data: Data(verifier.utf8))
        return Data(digest).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}
