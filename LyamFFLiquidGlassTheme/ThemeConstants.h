#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// ============================================================================
// MARK: - EDITABLE THEME VARIABLES (LYAM-TIFY LIQUID GLASS PURPLE)
// Adjust colors, blur strength, corner radii, and animation timings here.
// ============================================================================

// --- Brand Name ---
static NSString * const kLFBrandName              = @"Lyam-Tify";

// --- Color Palette (Hex) ---
static NSString * const kLFColorBgDeepHex         = @"#12081F"; // Near-black plum
static NSString * const kLFColorBgMidHex          = @"#2A1A4A"; // Deep indigo
static NSString * const kLFColorBgTopGlowHex      = @"#4B2A7A"; // Twilight violet
static NSString * const kLFColorPrimaryAccentHex  = @"#7B4BC2"; // Violet
static NSString * const kLFColorSecondaryAccentHex= @"#A77BD6"; // Orchid
static NSString * const kLFColorSoftHighlightHex  = @"#CDB4F0"; // Lavender
static NSString * const kLFColorBlushWhiteHex     = @"#F6E3EE"; // Glow / highlight
static NSString * const kLFColorWarmCloudHex      = @"#E8B4C8"; // Warm cloud tint

// --- Text & Icon Opacity ---
static const CGFloat kLFTextPrimaryAlpha          = 1.00;     // #FFFFFF
static const CGFloat kLFTextSecondaryAlpha        = 0.74;     // WCAG AA >= 4.5:1 over glass
static const CGFloat kLFIconInactiveAlpha         = 0.85;     // White @ 85%

// --- Luminous Liquid Glass Material ---
static const CGFloat kLFGlassFillAlphaMin         = 0.12;     // Visible frosted fill
static const CGFloat kLFGlassFillAlphaMax         = 0.18;     // Heavy glass fill
static const CGFloat kLFGlassBorderTopAlpha       = 0.58;     // Crisp top-left rim
static const CGFloat kLFGlassBorderBottomAlpha    = 0.12;     // Soft bottom-right rim
static const CGFloat kLFGlassSpecularTopAlpha     = 0.75;     // Top specular highlight
static const CGFloat kLFGlassShadowAlpha          = 0.45;     // Outer shadow opacity
static const CGFloat kLFGlassShadowRadius         = 20.0;
static const CGFloat kLFGlassShadowOffsetY        = 6.0;

// --- Corner Radii ---
static const CGFloat kLFCardCornerRadius          = 18.0;     // Glass tiles & cards
static const CGFloat kLFMiniPlayerCornerRadius    = 22.0;     // Floating capsule
static const CGFloat kLFTabBarCornerRadius        = 28.0;     // Floating glass pill
static const CGFloat kLFSheetCornerRadius         = 26.0;     // Context menus & sheets

// --- Atmospheric Background ---
static const CGFloat kLFCloudOpacityLow           = 0.22;     // Luminous drifting clouds
static const CGFloat kLFCloudOpacityHigh          = 0.32;
static const NSTimeInterval kLFCloudDriftDuration = 24.0;     // 20–30s subtle loop
static const CGFloat kLFFilmGrainOpacity          = 0.035;    // 3.5% 1:1 film grain
static const CGFloat kLFNowPlayingMultiplyAlpha   = 0.40;     // 40% purple tint multiply

// --- Animations ---
static const NSTimeInterval kLFSpringDuration     = 0.35;
static const CGFloat kLFSpringDamping             = 0.78;
static const CGFloat kLFPressScale                = 0.97;

// --- View Tags ---
static const NSInteger kLFTwilightBgTag           = 904201;
static const NSInteger kLFGlassContainerTag       = 904202;
static const NSInteger kLFProgressLineTag         = 904204;

// ============================================================================
// MARK: - COLOR & DETECTION HELPERS
// ============================================================================

static inline UIColor *LFColorFromHex(NSString *hex, CGFloat alpha) {
    NSString *clean = [hex stringByReplacingOccurrencesOfString:@"#" withString:@""];
    unsigned int rgb = 0;
    [[NSScanner scannerWithString:clean] scanHexInt:&rgb];
    return [UIColor colorWithRed:((rgb >> 16) & 0xFF) / 255.0
                           green:((rgb >> 8) & 0xFF) / 255.0
                            blue:(rgb & 0xFF) / 255.0
                           alpha:alpha];
}

static inline BOOL LFIsSpotifyGreen(UIColor *color) {
    if (!color) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    if (a < 0.05) return NO;
    return (g > 0.55 && r < 0.35 && b < 0.55 && (g - r) > 0.25);
}

// Detect opaque Spotify near-black backgrounds (#000000, #121212, #181818)
static inline BOOL LFIsSpotifyOpaqueBlack(UIColor *color) {
    if (!color) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    if (a < 0.85) return NO;
    return (r <= 0.12 && g <= 0.12 && b <= 0.13);
}

// Detect opaque Spotify dark-gray card backgrounds (#1E1E1E - #303030)
static inline BOOL LFIsSpotifyCardGray(UIColor *color) {
    if (!color) return NO;
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) return NO;
    if (a < 0.85) return NO;
    return (r > 0.12 && r <= 0.25 && g > 0.12 && g <= 0.25 && b > 0.12 && b <= 0.27 && fabs(r - b) < 0.05);
}

@interface LFTheme : NSObject
+ (UIColor *)bgDeep;
+ (UIColor *)bgMid;
+ (UIColor *)bgTopGlow;
+ (UIColor *)primaryAccent;
+ (UIColor *)secondaryAccent;
+ (UIColor *)softHighlight;
+ (UIColor *)blushWhite;
+ (UIColor *)warmCloud;
+ (UIColor *)textPrimary;
+ (UIColor *)textSecondary;
+ (UIColor *)iconInactive;

+ (UIFont *)headingSerifFontOfSize:(CGFloat)size;
+ (UIFont *)bodySansFontOfSize:(CGFloat)size weight:(UIFontWeight)weight;

+ (UIImage *)brandLogoImage;
+ (UIImage *)brandIconOfSize:(CGFloat)side;
+ (void)applySpringPressAnimationToView:(UIView *)view pressed:(BOOL)pressed;
+ (void)applyLavenderGlowToLayer:(CALayer *)layer radius:(CGFloat)radius opacity:(float)opacity;
+ (UIImage *)sharedFilmGrainImage;

// Lightweight glass card treatment (no stacked UIVisualEffectView for 120fps scrolling)
+ (void)applyGlassCardStyleToView:(UIView *)cardView cornerRadius:(CGFloat)radius;
// Recursively clear opaque #121212 containers so the twilight sky & glass pop everywhere
+ (void)clearDarkContainersInView:(UIView *)root depth:(NSInteger)depth;
@end

// Shared Luminous Liquid Glass Material View (Tab Bar, Mini Player, Headers, Sheets)
@interface LFLiquidGlassView : UIView
@property (nonatomic, assign) CGFloat cornerRadius;
@property (nonatomic, assign) BOOL heavyBlur;
@property (nonatomic, assign) BOOL showFocusGlow;
- (instancetype)initWithCornerRadius:(CGFloat)radius heavyBlur:(BOOL)heavyBlur;
- (void)applyToHostView:(UIView *)hostView;
@end

// Shared Twilight Sky + Drifting Streaky Clouds + 1:1 Film Grain
@interface LFTwilightBackgroundView : UIView
+ (void)attachToView:(UIView *)hostView;
@end

// ============================================================================
// MARK: - IMPLEMENTATION
// ============================================================================

@implementation LFTheme

+ (UIColor *)bgDeep          { return LFColorFromHex(kLFColorBgDeepHex, 1.0); }
+ (UIColor *)bgMid           { return LFColorFromHex(kLFColorBgMidHex, 1.0); }
+ (UIColor *)bgTopGlow       { return LFColorFromHex(kLFColorBgTopGlowHex, 1.0); }
+ (UIColor *)primaryAccent   { return LFColorFromHex(kLFColorPrimaryAccentHex, 1.0); }
+ (UIColor *)secondaryAccent { return LFColorFromHex(kLFColorSecondaryAccentHex, 1.0); }
+ (UIColor *)softHighlight   { return LFColorFromHex(kLFColorSoftHighlightHex, 1.0); }
+ (UIColor *)blushWhite      { return LFColorFromHex(kLFColorBlushWhiteHex, 1.0); }
+ (UIColor *)warmCloud       { return LFColorFromHex(kLFColorWarmCloudHex, kLFCloudOpacityLow); }
+ (UIColor *)textPrimary     { return [UIColor colorWithWhite:1.0 alpha:kLFTextPrimaryAlpha]; }
+ (UIColor *)textSecondary   { return [UIColor colorWithWhite:1.0 alpha:kLFTextSecondaryAlpha]; }
+ (UIColor *)iconInactive    { return [UIColor colorWithWhite:1.0 alpha:kLFIconInactiveAlpha]; }

+ (UIFont *)headingSerifFontOfSize:(CGFloat)size {
    UIFont *playfair = [UIFont fontWithName:@"PlayfairDisplay-Italic" size:size];
    if (playfair) return playfair;
    UIFont *bodoni = [UIFont fontWithName:@"BodoniSvtyTwoITCTT-BookIta" size:size];
    if (bodoni) return bodoni;

    UIFontDescriptor *base = [UIFontDescriptor preferredFontDescriptorWithTextStyle:UIFontTextStyleTitle1];
    UIFontDescriptor *serif = [base fontDescriptorWithDesign:UIFontDescriptorSystemDesignSerif];
    UIFontDescriptor *italic = [serif fontDescriptorWithSymbolicTraits:UIFontDescriptorTraitItalic];
    return [UIFont fontWithDescriptor:(italic ?: serif ?: base) size:size];
}

+ (UIFont *)bodySansFontOfSize:(CGFloat)size weight:(UIFontWeight)weight {
    return [UIFont systemFontOfSize:size weight:weight];
}

+ (UIImage *)brandLogoImage {
    static UIImage *logo = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        logo = [UIImage imageNamed:@"LyamTifyLogo.png"];
    });
    return logo;
}

+ (UIImage *)brandIconOfSize:(CGFloat)side {
    UIImage *src = [self brandLogoImage];
    if (!src) return nil;
    CGRect rect = CGRectMake(0, 0, side, side);
    UIGraphicsBeginImageContextWithOptions(rect.size, NO, 0.0);
    [[UIBezierPath bezierPathWithRoundedRect:rect cornerRadius:side * 0.28] addClip];
    [src drawInRect:rect];
    UIImage *rounded = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [rounded imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
}

+ (void)applySpringPressAnimationToView:(UIView *)view pressed:(BOOL)pressed {
    [UIView animateWithDuration:kLFSpringDuration
                          delay:0
         usingSpringWithDamping:kLFSpringDamping
          initialSpringVelocity:0.4
                        options:UIViewAnimationOptionAllowUserInteraction | UIViewAnimationOptionBeginFromCurrentState
                     animations:^{
        view.transform = pressed ? CGAffineTransformMakeScale(kLFPressScale, kLFPressScale) : CGAffineTransformIdentity;
    } completion:nil];
}

+ (void)applyLavenderGlowToLayer:(CALayer *)layer radius:(CGFloat)radius opacity:(float)opacity {
    layer.shadowColor = [self softHighlight].CGColor;
    layer.shadowRadius = radius;
    layer.shadowOpacity = opacity;
    layer.shadowOffset = CGSizeZero;
}

+ (UIImage *)sharedFilmGrainImage {
    static UIImage *grainImage = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        const int size = 128;
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(size, size), NO, 0.0);
        CGContextRef ctx = UIGraphicsGetCurrentContext();
        uint32_t seed = 0x9E3779B9;
        for (int y = 0; y < size; y++) {
            for (int x = 0; x < size; x++) {
                seed = seed * 1664525u + 1013904223u;
                CGFloat lum = ((seed >> 24) & 0xFF) / 255.0;
                CGContextSetFillColorWithColor(ctx, [UIColor colorWithWhite:lum alpha:kLFFilmGrainOpacity].CGColor);
                CGContextFillRect(ctx, CGRectMake(x, y, 1, 1));
            }
        }
        grainImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });
    return grainImage;
}

+ (void)applyGlassCardStyleToView:(UIView *)cardView cornerRadius:(CGFloat)radius {
    if (!cardView || cardView.bounds.size.width < 20 || cardView.bounds.size.height < 20) return;

    cardView.backgroundColor = [UIColor clearColor];
    cardView.layer.cornerRadius = radius;
    cardView.layer.cornerCurve = kCACornerCurveContinuous;
    cardView.layer.borderWidth = 1.0;
    cardView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.28].CGColor;
    cardView.clipsToBounds = YES;

    // Insert or update diagonal liquid-glass sheen layer at index 0
    static NSString * const kSheenName = @"LFGlassSheenLayer";
    CAGradientLayer *sheen = nil;
    for (CALayer *sub in cardView.layer.sublayers) {
        if ([sub.name isEqualToString:kSheenName]) {
            sheen = (CAGradientLayer *)sub;
            break;
        }
    }
    if (!sheen) {
        sheen = [CAGradientLayer layer];
        sheen.name = kSheenName;
        sheen.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.20].CGColor,
            (id)LFColorFromHex(kLFColorSoftHighlightHex, 0.11).CGColor,
            (id)LFColorFromHex(kLFColorPrimaryAccentHex, 0.09).CGColor
        ];
        sheen.locations = @[@0.0, @0.45, @1.0];
        sheen.startPoint = CGPointMake(0.0, 0.0);
        sheen.endPoint = CGPointMake(1.0, 1.0);
        [cardView.layer insertSublayer:sheen atIndex:0];
    }
    if (!CGRectEqualToRect(sheen.frame, cardView.bounds)) {
        sheen.frame = cardView.bounds;
    }
}

+ (void)clearDarkContainersInView:(UIView *)root depth:(NSInteger)depth {
    if (!root || depth > 7) return;
    if (root.tag == kLFTwilightBgTag || root.tag == kLFGlassContainerTag) return;
    if ([root isKindOfClass:[UIImageView class]] ||
        [root isKindOfClass:[UILabel class]] ||
        [root isKindOfClass:[UITabBar class]]) {
        return;
    }

    if (LFIsSpotifyOpaqueBlack(root.backgroundColor)) {
        root.backgroundColor = [UIColor clearColor];
    } else if (LFIsSpotifyCardGray(root.backgroundColor) &&
               root.bounds.size.width > 40 &&
               root.bounds.size.height >= 28 &&
               root.bounds.size.height <= 360) {
        CGFloat r = root.layer.cornerRadius > 4.0 ? root.layer.cornerRadius : kLFCardCornerRadius;
        [self applyGlassCardStyleToView:root cornerRadius:r];
    }

    for (UIView *sub in root.subviews) {
        [self clearDarkContainersInView:sub depth:depth + 1];
    }
}

@end

// ============================================================================
// MARK: - LFLiquidGlassView (Luminous Refraction + Specular Rim)
// ============================================================================

@interface LFLiquidGlassView ()
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CAGradientLayer *tintSheenLayer;
@property (nonatomic, strong) CAGradientLayer *innerBorderLayer;
@property (nonatomic, strong) CAShapeLayer *innerBorderMask;
@property (nonatomic, strong) CAGradientLayer *specularRimLayer;
@end

@implementation LFLiquidGlassView

- (instancetype)initWithCornerRadius:(CGFloat)radius heavyBlur:(BOOL)heavyBlur {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _cornerRadius = radius;
        _heavyBlur = heavyBlur;
        self.tag = kLFGlassContainerTag;
        self.userInteractionEnabled = NO;
        self.clipsToBounds = NO;

        // Soft outer shadow: 0 6px 20px rgba(18,8,31,0.45)
        self.layer.shadowColor = LFColorFromHex(kLFColorBgDeepHex, 1.0).CGColor;
        self.layer.shadowOpacity = kLFGlassShadowAlpha;
        self.layer.shadowRadius = kLFGlassShadowRadius;
        self.layer.shadowOffset = CGSizeMake(0, kLFGlassShadowOffsetY);

        // Use SystemThinMaterialDark / SystemChromeMaterialDark so blur stays luminous, not flat black
        UIBlurEffectStyle style = heavyBlur ? UIBlurEffectStyleSystemThinMaterialDark : UIBlurEffectStyleSystemUltraThinMaterialDark;
        _blurView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:style]];
        _blurView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _blurView.layer.cornerRadius = radius;
        _blurView.layer.cornerCurve = kCACornerCurveContinuous;
        _blurView.clipsToBounds = YES;
        [self addSubview:_blurView];

        // Luminous diagonal liquid-glass sheen (white -> lavender -> orchid tint)
        _tintSheenLayer = [CAGradientLayer layer];
        _tintSheenLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:(heavyBlur ? 0.22 : 0.16)].CGColor,
            (id)LFColorFromHex(kLFColorSoftHighlightHex, 0.14).CGColor,
            (id)LFColorFromHex(kLFColorSecondaryAccentHex, 0.08).CGColor
        ];
        _tintSheenLayer.locations = @[@0.0, @0.45, @1.0];
        _tintSheenLayer.startPoint = CGPointMake(0.0, 0.0);
        _tintSheenLayer.endPoint = CGPointMake(1.0, 1.0);
        [_blurView.contentView.layer addSublayer:_tintSheenLayer];

        // Crisp 1.25px inner gradient border (top-left bright white -> lavender -> subtle bottom-right)
        _innerBorderLayer = [CAGradientLayer layer];
        _innerBorderLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:kLFGlassBorderTopAlpha].CGColor,
            (id)[LFTheme softHighlight].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:kLFGlassBorderBottomAlpha].CGColor
        ];
        _innerBorderLayer.locations = @[@0.0, @0.35, @1.0];
        _innerBorderLayer.startPoint = CGPointMake(0.0, 0.0);
        _innerBorderLayer.endPoint = CGPointMake(1.0, 1.0);

        _innerBorderMask = [CAShapeLayer layer];
        _innerBorderMask.fillColor = [UIColor clearColor].CGColor;
        _innerBorderMask.strokeColor = [UIColor whiteColor].CGColor;
        _innerBorderMask.lineWidth = 1.25;
        _innerBorderLayer.mask = _innerBorderMask;
        [_blurView.contentView.layer addSublayer:_innerBorderLayer];

        // Specular highlight along top rim
        _specularRimLayer = [CAGradientLayer layer];
        _specularRimLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor,
            (id)LFColorFromHex(kLFColorBlushWhiteHex, kLFGlassSpecularTopAlpha).CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor
        ];
        _specularRimLayer.startPoint = CGPointMake(0.0, 0.5);
        _specularRimLayer.endPoint = CGPointMake(1.0, 0.5);
        [_blurView.contentView.layer addSublayer:_specularRimLayer];
    }
    return self;
}

- (void)setShowFocusGlow:(BOOL)showFocusGlow {
    _showFocusGlow = showFocusGlow;
    if (showFocusGlow) {
        _innerBorderLayer.colors = @[
            (id)[LFTheme blushWhite].CGColor,
            (id)[LFTheme softHighlight].CGColor,
            (id)[LFTheme secondaryAccent].CGColor
        ];
        [LFTheme applyLavenderGlowToLayer:self.layer radius:12.0 opacity:0.55f];
    } else {
        _innerBorderLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:kLFGlassBorderTopAlpha].CGColor,
            (id)[LFTheme softHighlight].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:kLFGlassBorderBottomAlpha].CGColor
        ];
        self.layer.shadowColor = LFColorFromHex(kLFColorBgDeepHex, 1.0).CGColor;
        self.layer.shadowOpacity = kLFGlassShadowAlpha;
        self.layer.shadowRadius = kLFGlassShadowRadius;
        self.layer.shadowOffset = CGSizeMake(0, kLFGlassShadowOffsetY);
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (CGRectIsEmpty(self.bounds)) return;
    _blurView.frame = self.bounds;
    _blurView.layer.cornerRadius = _cornerRadius;
    _tintSheenLayer.frame = self.bounds;

    CGRect insetRect = CGRectInset(self.bounds, 0.6, 0.6);
    _innerBorderLayer.frame = self.bounds;
    _innerBorderMask.path = [UIBezierPath bezierPathWithRoundedRect:insetRect cornerRadius:_cornerRadius].CGPath;

    _specularRimLayer.frame = CGRectMake(_cornerRadius * 0.45, 0.5, MAX(0, self.bounds.size.width - _cornerRadius * 0.9), 1.5);
    self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:_cornerRadius].CGPath;
}

- (void)applyToHostView:(UIView *)hostView {
    if (!hostView) return;
    if ([hostView viewWithTag:kLFGlassContainerTag]) return;
    self.frame = hostView.bounds;
    self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    hostView.backgroundColor = [UIColor clearColor];
    [hostView insertSubview:self atIndex:0];
}

@end

// ============================================================================
// MARK: - LFTwilightBackgroundView
// ============================================================================

@interface LFTwilightBackgroundView ()
@property (nonatomic, strong) CAGradientLayer *baseGradient;
@property (nonatomic, strong) CAGradientLayer *cloudStreakA;
@property (nonatomic, strong) CAGradientLayer *cloudStreakB;
@property (nonatomic, strong) UIView *grainOverlayView;
@end

@implementation LFTwilightBackgroundView

+ (void)attachToView:(UIView *)hostView {
    if (!hostView || [hostView viewWithTag:kLFTwilightBgTag]) return;
    LFTwilightBackgroundView *bg = [[LFTwilightBackgroundView alloc] initWithFrame:hostView.bounds];
    bg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    bg.userInteractionEnabled = NO;
    bg.tag = kLFTwilightBgTag;
    hostView.backgroundColor = [UIColor clearColor];
    [hostView insertSubview:bg atIndex:0];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.clipsToBounds = YES;

        // Vertical twilight sky (#4B2A7A -> #2A1A4A -> #12081F)
        _baseGradient = [CAGradientLayer layer];
        _baseGradient.colors = @[
            (id)[LFTheme bgTopGlow].CGColor,
            (id)[LFTheme bgMid].CGColor,
            (id)[LFTheme bgDeep].CGColor
        ];
        _baseGradient.locations = @[@0.0, @0.45, @1.0];
        _baseGradient.startPoint = CGPointMake(0.5, 0.0);
        _baseGradient.endPoint = CGPointMake(0.5, 1.0);
        [self.layer addSublayer:_baseGradient];

        // Luminous drifting streaky lavender/pink clouds
        _cloudStreakA = [self makeCloudLayerWithColor:LFColorFromHex(kLFColorSoftHighlightHex, kLFCloudOpacityHigh)
                                                angle:CGPointMake(0.0, 0.12)
                                                  end:CGPointMake(1.0, 0.88)];
        [self.layer addSublayer:_cloudStreakA];

        _cloudStreakB = [self makeCloudLayerWithColor:LFColorFromHex(kLFColorWarmCloudHex, kLFCloudOpacityLow)
                                                angle:CGPointMake(1.0, 0.18)
                                                  end:CGPointMake(0.0, 0.82)];
        [self.layer addSublayer:_cloudStreakB];

        // True 1:1 tiled film grain via colorWithPatternImage
        _grainOverlayView = [[UIView alloc] initWithFrame:self.bounds];
        _grainOverlayView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        _grainOverlayView.userInteractionEnabled = NO;
        _grainOverlayView.backgroundColor = [UIColor colorWithPatternImage:[LFTheme sharedFilmGrainImage]];
        [self addSubview:_grainOverlayView];

        [self startCloudAnimations];
    }
    return self;
}

- (CAGradientLayer *)makeCloudLayerWithColor:(UIColor *)color angle:(CGPoint)start end:(CGPoint)end {
    CAGradientLayer *layer = [CAGradientLayer layer];
    layer.colors = @[
        (id)[UIColor clearColor].CGColor,
        (id)color.CGColor,
        (id)LFColorFromHex(kLFColorBlushWhiteHex, 0.16).CGColor,
        (id)[UIColor clearColor].CGColor
    ];
    layer.locations = @[@0.0, @0.35, @0.58, @1.0];
    layer.startPoint = start;
    layer.endPoint = end;
    return layer;
}

- (void)startCloudAnimations {
    CABasicAnimation *driftA = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
    driftA.fromValue = @(-22.0);
    driftA.toValue = @(22.0);
    driftA.duration = kLFCloudDriftDuration;
    driftA.autoreverses = YES;
    driftA.repeatCount = HUGE_VALF;
    driftA.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [_cloudStreakA addAnimation:driftA forKey:@"lf_cloudDriftA"];

    CABasicAnimation *driftB = [CABasicAnimation animationWithKeyPath:@"transform.translation.y"];
    driftB.fromValue = @(-16.0);
    driftB.toValue = @(16.0);
    driftB.duration = kLFCloudDriftDuration + 4.0;
    driftB.autoreverses = YES;
    driftB.repeatCount = HUGE_VALF;
    driftB.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [_cloudStreakB addAnimation:driftB forKey:@"lf_cloudDriftB"];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    _baseGradient.frame = self.bounds;
    _grainOverlayView.frame = self.bounds;

    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    _cloudStreakA.frame = CGRectMake(-36, h * 0.04, w + 72, h * 0.46);
    _cloudStreakB.frame = CGRectMake(-36, h * 0.40, w + 72, h * 0.48);
}

@end
