import Foundation
import SwiftUI

enum LFTrackSource: String, Codable, Equatable {
    case local
    case spotify
    case ambientDemo
}

struct LFTrack: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let artworkURL: String?
    let audioURL: String?       // Local file name in Documents/LocalAudio or remote preview URL
    let spotifyURI: String?
    let source: LFTrackSource
    let accentHex: String
    var synthBaseFreq: Double = 220.0

    var durationFormatted: String {
        let total = max(0, Int(duration))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

struct LFPlaylist: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let artworkURL: String?
    let isSpotify: Bool
    var tracks: [LFTrack]
    let accentHex: String
}

struct LFBrowseCategory: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let gradientHexA: String
    let gradientHexB: String
}

struct LFSpotifyProfile: Codable {
    let id: String
    let displayName: String
    let email: String?
    let product: String?
    let imageURL: String?
}

enum LFTab: Int, CaseIterable, Identifiable {
    case home = 0
    case search = 1
    case library = 2
    case brand = 3

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home:    return "Home"
        case .search:  return "Search"
        case .library: return "Your Library"
        case .brand:   return LFConfig.appName
        }
    }

    var systemIcon: String {
        switch self {
        case .home:    return "house"
        case .search:  return "magnifyingglass"
        case .library: return "books.vertical"
        case .brand:   return "sparkles"
        }
    }

    var activeSystemIcon: String {
        switch self {
        case .home:    return "house.fill"
        case .search:  return "magnifyingglass"
        case .library: return "books.vertical.fill"
        case .brand:   return "sparkles"
        }
    }
}

enum LFSeedCatalog {
    static let demoTracks: [LFTrack] = [
        LFTrack(id: "demo-1", title: "Twilight Silhouette", artist: "Lyam FF", album: "Violet Horizon", duration: 198, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#7B4BC2", synthBaseFreq: 220.0),
        LFTrack(id: "demo-2", title: "Orchid Drift", artist: "Velvet Clouds", album: "Afterglow", duration: 214, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#A77BD6", synthBaseFreq: 246.94),
        LFTrack(id: "demo-3", title: "Lavender Haze 4AM", artist: "Nocturne", album: "Glass Sky", duration: 184, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#CDB4F0", synthBaseFreq: 196.0),
        LFTrack(id: "demo-4", title: "Plum Reverie", artist: "Aura & Echo", album: "Midnight Bloom", duration: 226, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#4B2A7A", synthBaseFreq: 261.63),
        LFTrack(id: "demo-5", title: "Blush Static", artist: "Dreamstate", album: "35mm Sky", duration: 176, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#E8B4C8", synthBaseFreq: 293.66),
        LFTrack(id: "demo-6", title: "Indigo Pulse", artist: "Lyam FF", album: "Violet Horizon", duration: 205, artworkURL: nil, audioURL: nil, spotifyURI: nil, source: .ambientDemo, accentHex: "#2A1A4A", synthBaseFreq: 174.61)
    ]

    static let demoPlaylists: [LFPlaylist] = [
        LFPlaylist(id: "pl-1", name: "Twilight Sky Mix", subtitle: "Dreamy violet & ethereal synths", artworkURL: nil, isSpotify: false, tracks: demoTracks, accentHex: "#7B4BC2"),
        LFPlaylist(id: "pl-2", name: "Late Night Glass", subtitle: "Moody 2AM reflections", artworkURL: nil, isSpotify: false, tracks: Array(demoTracks.reversed()), accentHex: "#A77BD6"),
        LFPlaylist(id: "pl-3", name: "Blush Horizon", subtitle: "Soft ambient & shoegaze", artworkURL: nil, isSpotify: false, tracks: [demoTracks[0], demoTracks[2], demoTracks[4]], accentHex: "#E8B4C8"),
        LFPlaylist(id: "pl-4", name: "Plum Frequencies", subtitle: "Deep indigo instrumentals", artworkURL: nil, isSpotify: false, tracks: [demoTracks[1], demoTracks[3], demoTracks[5]], accentHex: "#4B2A7A")
    ]

    static let categories: [LFBrowseCategory] = [
        LFBrowseCategory(id: "cat-1", title: "Dream Pop", subtitle: "Ethereal & hazy", icon: "cloud.moon.fill", gradientHexA: "#7B4BC2", gradientHexB: "#2A1A4A"),
        LFBrowseCategory(id: "cat-2", title: "Synthwave", subtitle: "Neon twilight", icon: "waveform.path.ecg", gradientHexA: "#A77BD6", gradientHexB: "#4B2A7A"),
        LFBrowseCategory(id: "cat-3", title: "Shoegaze", subtitle: "Lush reverb walls", icon: "sparkles", gradientHexA: "#CDB4F0", gradientHexB: "#7B4BC2"),
        LFBrowseCategory(id: "cat-4", title: "Ambient", subtitle: "Deep focus & drift", icon: "moon.stars.fill", gradientHexA: "#4B2A7A", gradientHexB: "#12081F"),
        LFBrowseCategory(id: "cat-5", title: "Electronic", subtitle: "Liquid bass & pads", icon: "dot.radiowaves.left.and.right", gradientHexA: "#E8B4C8", gradientHexB: "#7B4BC2"),
        LFBrowseCategory(id: "cat-6", title: "Night Drive", subtitle: "Late-hour rotation", icon: "car.fill", gradientHexA: "#2A1A4A", gradientHexB: "#12081F")
    ]
}
