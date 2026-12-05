import SwiftUI
import UIKit

// ============================================================================
// MARK: - EDITABLE THEME VARIABLES (LYAM-TIFY LIQUID GLASS PURPLE)
// Edit colors, blur strength, corner radii, and animation timings here.
// ============================================================================

enum LFConfig {
    // Brand
    static let appName = "Lyam-Tify"

    // Palette Hex
    static let bgDeepHex         = "#12081F" // Near-black plum
    static let bgMidHex          = "#2A1A4A" // Deep indigo
    static let bgTopGlowHex      = "#4B2A7A" // Twilight violet
    static let primaryAccentHex   = "#7B4BC2" // Violet
    static let secondaryAccentHex = "#A77BD6" // Orchid
    static let softHighlightHex  = "#CDB4F0" // Lavender
    static let blushWhiteHex     = "#F6E3EE" // Glow / highlight
    static let warmCloudHex      = "#E8B4C8" // Warm cloud tint

    // Text & Icon Opacities
    static let textPrimaryOpacity: Double   = 1.00
    static let textSecondaryOpacity: Double = 0.72 // WCAG AA compliant over glass
    static let iconInactiveOpacity: Double  = 0.85

    // Liquid Glass Material
    static let glassFillAlpha: Double       = 0.12 // 0.08 - 0.14 range
    static let glassHeavyFillAlpha: Double  = 0.16
    static let glassBlurRadius: CGFloat     = 30.0 // 24 - 40px
    static let glassSaturation: Double      = 1.60 // ~160% saturation boost
    static let borderTopAlpha: Double       = 0.48 // Top-left inner border
    static let borderBottomAlpha: Double    = 0.06 // Bottom-right inner border
    static let specularTopAlpha: Double     = 0.65 // Top rim light
    static let shadowOpacity: Double        = 0.45
    static let shadowRadius: CGFloat        = 24.0
    static let shadowY: CGFloat             = 8.0

    // Corner Radii
    static let cardCornerRadius: CGFloat       = 22.0 // 20 - 28px
    static let miniPlayerCornerRadius: CGFloat = 24.0
    static let tabBarCornerRadius: CGFloat     = 28.0
    static let sheetCornerRadius: CGFloat      = 28.0

    // Background Atmosphere
    static let cloudOpacityLow: Double         = 0.18
    static let cloudOpacityHigh: Double        = 0.26
    static let cloudDriftDuration: Double      = 24.0 // 20 - 30s loop
    static let filmGrainOpacity: Double        = 0.035 // 3 - 5%
    static let nowPlayingMultiplyAlpha: Double = 0.40

    // Animations
    static let springDuration: Double          = 0.35
    static let pressScale: CGFloat             = 0.97
}

// ============================================================================
// MARK: - SHARED COLORS & TYPOGRAPHY
// ============================================================================

extension Color {
    init(hex: String, opacity: Double = 1.0) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }

    static let lfBgDeep          = Color(hex: LFConfig.bgDeepHex)
    static let lfBgMid           = Color(hex: LFConfig.bgMidHex)
    static let lfBgTopGlow       = Color(hex: LFConfig.bgTopGlowHex)
    static let lfPrimaryAccent   = Color(hex: LFConfig.primaryAccentHex)
    static let lfSecondaryAccent = Color(hex: LFConfig.secondaryAccentHex)
    static let lfSoftHighlight   = Color(hex: LFConfig.softHighlightHex)
    static let lfBlushWhite      = Color(hex: LFConfig.blushWhiteHex)
    static let lfWarmCloud       = Color(hex: LFConfig.warmCloudHex)

    static let lfTextPrimary     = Color.white.opacity(LFConfig.textPrimaryOpacity)
    static let lfTextSecondary   = Color.white.opacity(LFConfig.textSecondaryOpacity)
    static let lfIconInactive    = Color.white.opacity(LFConfig.iconInactiveOpacity)
}

enum LFThemeFont {
    static func headingSerif(size: CGFloat) -> Font {
        if UIFont(name: "BodoniSvtyTwoITCTT-BookIta", size: size) != nil {
            return .custom("BodoniSvtyTwoITCTT-BookIta", size: size)
        }
        return .system(size: size, weight: .semibold, design: .serif).italic()
    }

    static func bodySans(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}

// ============================================================================
// MARK: - SHARED LIQUID GLASS MATERIAL & SPRING BUTTON STYLE
// ============================================================================

struct LiquidGlassBackdrop: UIViewRepresentable {
    var style: UIBlurEffect.Style

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: style))
        return view
    }

    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {
        uiView.effect = UIBlurEffect(style: style)
    }
}

struct LiquidGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = LFConfig.cardCornerRadius
    var heavy: Bool = false
    var focusGlow: Bool = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                ZStack {
                    LiquidGlassBackdrop(style: heavy ? .systemThinMaterialDark : .systemUltraThinMaterialDark)
                    LinearGradient(
                        colors: [
                            Color.white.opacity(heavy ? LFConfig.glassHeavyFillAlpha : LFConfig.glassFillAlpha),
                            Color.lfSoftHighlight.opacity(0.10),
                            Color.lfPrimaryAccent.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
                .clipShape(shape)
                .saturation(LFConfig.glassSaturation)
            }
            .overlay {
                shape
                    .strokeBorder(
                        LinearGradient(
                            colors: focusGlow
                            ? [Color.lfBlushWhite, Color.lfSoftHighlight, Color.lfSecondaryAccent]
                            : [
                                Color.white.opacity(LFConfig.borderTopAlpha),
                                Color.lfSoftHighlight.opacity(0.35),
                                Color.white.opacity(LFConfig.borderBottomAlpha)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: focusGlow ? 1.5 : 1.0
                    )
            }
            .overlay(alignment: .top) {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.clear, Color.lfBlushWhite.opacity(LFConfig.specularTopAlpha), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1.2)
                    .padding(.horizontal, cornerRadius * 0.6)
                    .padding(.top, 0.5)
                    .allowsHitTesting(false)
            }
            .shadow(
                color: focusGlow
                ? Color.lfSoftHighlight.opacity(0.45)
                : Color.lfBgDeep.opacity(LFConfig.shadowOpacity),
                radius: focusGlow ? 16 : LFConfig.shadowRadius,
                x: 0,
                y: focusGlow ? 0 : LFConfig.shadowY
            )
    }
}

extension View {
    func liquidGlass(
        cornerRadius: CGFloat = LFConfig.cardCornerRadius,
        heavy: Bool = false,
        focusGlow: Bool = false
    ) -> some View {
        modifier(LiquidGlassModifier(cornerRadius: cornerRadius, heavy: heavy, focusGlow: focusGlow))
    }

    func glassBodyTracking() -> some View {
        self.tracking(0.35)
    }
}

struct LFSpringButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? LFConfig.pressScale : 1.0)
            .animation(.spring(response: LFConfig.springDuration, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

// ============================================================================
// MARK: - TWILIGHT ATMOSPHERIC SKY + DRIFTING CLOUDS + FILM GRAIN
// ============================================================================

enum LFFilmGrainProvider {
    static let tileImage: UIImage = {
        let size = 128
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            var seed: UInt32 = 0x9E3779B9
            for y in 0..<size {
                for x in 0..<size {
                    seed = seed &* 1664525 &+ 1013904223
                    let lum = CGFloat((seed >> 24) & 0xFF) / 255.0
                    ctx.cgContext.setFillColor(UIColor(white: lum, alpha: LFConfig.filmGrainOpacity).cgColor)
                    ctx.cgContext.fill(CGRect(x: x, y: y, width: 1, height: 1))
                }
            }
        }
    }()
}

struct TwilightBackgroundView: View {
    @State private var drift = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base twilight vertical gradient (#4B2A7A -> #2A1A4A -> #12081F)
                LinearGradient(
                    colors: [.lfBgTopGlow, .lfBgMid, .lfBgDeep],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Soft blurred streaky cloud wisps
                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.lfSoftHighlight.opacity(LFConfig.cloudOpacityHigh),
                                Color.lfBlushWhite.opacity(0.14),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: geo.size.width * 1.35, height: geo.size.height * 0.42)
                    .rotationEffect(.degrees(-14))
                    .blur(radius: 48)
                    .offset(x: drift ? 28 : -28, y: -geo.size.height * 0.25)

                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.lfWarmCloud.opacity(LFConfig.cloudOpacityLow),
                                Color.lfSecondaryAccent.opacity(0.18),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * 1.4, height: geo.size.height * 0.38)
                    .rotationEffect(.degrees(11))
                    .blur(radius: 56)
                    .offset(x: drift ? -24 : 24, y: geo.size.height * 0.14)

                // 1:1 tiled subtle film grain
                Image(uiImage: LFFilmGrainProvider.tileImage)
                    .resizable(resizingMode: .tile)
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()
            .onAppear {
                withAnimation(.easeInOut(duration: LFConfig.cloudDriftDuration).repeatForever(autoreverses: true)) {
                    drift = true
                }
            }
        }
    }
}
