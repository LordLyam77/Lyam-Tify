%config(generator=internal);

#import "ThemeConstants.h"
#import <objc/runtime.h>

// ============================================================================
// MARK: - SPOTIFY 9.1.78 / CHROMA.PW CLASS FORWARD DECLARATIONS
// ============================================================================

@interface SPTEncoreLabel : UILabel
@end

@interface SPTEncoreIconView : UIImageView
@end

@interface SPTNowPlayingPlayButton : UIButton
@end

@interface SPTNowPlayingSliderV2 : UISlider
@end

@interface SPTNowPlayingBar : UIView
@end

@interface SGGlassView : UIView
@end

// ============================================================================
// MARK: - HELPER: CLASS NAME MATCHING (SAFE FOR SWIFT-MANGLED NAMES)
// ============================================================================

static inline BOOL LFClassMatches(id obj, NSString *substring) {
    if (!obj) return NO;
    return [NSStringFromClass([obj class]) containsString:substring];
}

static inline void LFStylePlayButtonGradient(UIButton *button) {
    if (!button || button.bounds.size.width < 12.0) return;
    static NSString * const kPlayGradKey = @"LFPlayGradientLayer";
    CAGradientLayer *grad = objc_getAssociatedObject(button, (__bridge const void *)kPlayGradKey);
    if (!grad) {
        grad = [CAGradientLayer layer];
        grad.colors = @[
            (id)[LFTheme secondaryAccent].CGColor, // #A77BD6 Orchid
            (id)[LFTheme primaryAccent].CGColor    // #7B4BC2 Violet
        ];
        grad.startPoint = CGPointMake(0.15, 0.0);
        grad.endPoint = CGPointMake(0.85, 1.0);
        [button.layer insertSublayer:grad atIndex:0];
        objc_setAssociatedObject(button, (__bridge const void *)kPlayGradKey, grad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    grad.frame = button.bounds;
    grad.cornerRadius = MIN(button.bounds.size.width, button.bounds.size.height) * 0.5;
    button.backgroundColor = [UIColor clearColor];
    button.tintColor = [LFTheme textPrimary];
    [LFTheme applyLavenderGlowToLayer:button.layer radius:18.0 opacity:0.65f];
}

// ============================================================================
// MARK: - 0. GLOBAL ACCENTS, CONTROLS, HEADERS & SHEETS
// ============================================================================

// Replace Spotify Green (#1DB954 / #1ED760) globally in UIKit controls
%hook UIView
- (void)setTintColor:(UIColor *)tintColor {
    if (LFIsSpotifyGreen(tintColor)) {
        tintColor = [LFTheme secondaryAccent];
    }
    %orig(tintColor);
}

- (void)setBackgroundColor:(UIColor *)backgroundColor {
    if (LFIsSpotifyGreen(backgroundColor)) {
        backgroundColor = [LFTheme primaryAccent];
    }
    %orig(backgroundColor);
}

- (void)didMoveToWindow {
    %orig;
    if (!self.window) return;

    // ------------------------------------------------------------------------
    // SCREEN 1: HOME (Home_EvoPageImpl, HomeHeaderView, HomeCard, SGHomeGradientView)
    // ------------------------------------------------------------------------
    if (LFClassMatches(self, @"SGHomeGradientView") || LFClassMatches(self, @"Home_EvoPageImpl")) {
        [LFTwilightBackgroundView attachToView:self];
    } else if (LFClassMatches(self, @"HomeCard") || LFClassMatches(self, @"Home_AnchorsAndShortcuts")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFCardCornerRadius heavyBlur:NO];
        [glass applyToHostView:self];
    } else if (LFClassMatches(self, @"HomeHeaderView")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFCardCornerRadius heavyBlur:NO];
        [glass applyToHostView:self];
    }

    // ------------------------------------------------------------------------
    // SCREEN 2: SEARCH (SearchBar, SearchField, SearchHeaderFind, SGRSearchCardPlate)
    // ------------------------------------------------------------------------
    else if (LFClassMatches(self, @"SGRSearchCardPlate")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFCardCornerRadius heavyBlur:NO];
        [glass applyToHostView:self];
    } else if (LFClassMatches(self, @"SearchHeaderFind") || LFClassMatches(self, @"SearchToolBar")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:22.0 heavyBlur:NO];
        [glass applyToHostView:self];
    }

    // ------------------------------------------------------------------------
    // SCREEN 3: LIBRARY (YourLibraryContent, YourLibraryHeaderView, YourLibraryFolderHeader)
    // ------------------------------------------------------------------------
    else if (LFClassMatches(self, @"YourLibraryContent")) {
        [LFTwilightBackgroundView attachToView:self];
    } else if (LFClassMatches(self, @"YourLibraryHeaderView") || LFClassMatches(self, @"YourLibrarySearchHeaderView")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFCardCornerRadius heavyBlur:NO];
        [glass applyToHostView:self];
    } else if (LFClassMatches(self, @"YourLibraryFolderHeader")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:20.0 heavyBlur:NO];
        [glass applyToHostView:self];
    }

    // ------------------------------------------------------------------------
    // SCREEN 4: NOW PLAYING (NowPlaying_BarPageImpl, Queue/Share buttons)
    // ------------------------------------------------------------------------
    else if (LFClassMatches(self, @"NowPlaying_BarPageImpl")) {
        [LFTwilightBackgroundView attachToView:self];
    } else if (LFClassMatches(self, @"QueueButtonNowPlaying") || LFClassMatches(self, @"ShareButtonNowPlayingView")) {
        self.tintColor = [LFTheme iconInactive];
    }

    // ------------------------------------------------------------------------
    // SCREEN 5: MINI PLAYER (SGRMiniPlayer, NowPlayingBarContainer, SPTNowPlayingBar)
    // ------------------------------------------------------------------------
    else if (LFClassMatches(self, @"SGRMiniPlayer") || LFClassMatches(self, @"NowPlayingBarContainer")) {
        self.layer.cornerRadius = kLFMiniPlayerCornerRadius;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
        [glass applyToHostView:self];
    }

    // ------------------------------------------------------------------------
    // SCREEN 6: TAB BAR (SGRSystemTabBar, SGRTabBarHost)
    // ------------------------------------------------------------------------
    else if (LFClassMatches(self, @"SGRSystemTabBar") || LFClassMatches(self, @"SGRTabBarHost")) {
        self.layer.cornerRadius = kLFTabBarCornerRadius;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFTabBarCornerRadius heavyBlur:YES];
        [glass applyToHostView:self];
    }

    // Context menus, sheets & popups: heavy blur glass + lavender border
    else if (LFClassMatches(self, @"_UIContextMenuContainerView") || LFClassMatches(self, @"UIDropShadowView")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFSheetCornerRadius heavyBlur:YES];
        glass.showFocusGlow = YES;
        [glass applyToHostView:self];
    }
}
%end

// Navigation Headers: transparent glass that blurs scrolling content underneath
%hook UINavigationBar
- (void)didMoveToWindow {
    %orig;
    if (!self.window) return;
    UINavigationBarAppearance *appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithTransparentBackground];
    appearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    appearance.backgroundColor = [UIColor colorWithWhite:1.0 alpha:kLFGlassFillAlphaMin];
    appearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: [LFTheme textPrimary],
        NSFontAttributeName: [LFTheme bodySansFontOfSize:17.0 weight:UIFontWeightSemibold]
    };
    appearance.largeTitleTextAttributes = @{
        NSForegroundColorAttributeName: [LFTheme textPrimary],
        NSFontAttributeName: [LFTheme headingSerifFontOfSize:34.0]
    };
    self.standardAppearance = appearance;
    self.scrollEdgeAppearance = appearance;
    self.compactAppearance = appearance;
    self.tintColor = [LFTheme softHighlight];
}
%end

// Toggles, Sliders, Progress Bars & Spring Press Controls
%hook UISwitch
- (void)didMoveToWindow {
    %orig;
    self.onTintColor = [LFTheme primaryAccent];
    self.thumbTintColor = [LFTheme blushWhite];
}
%end

%hook UISlider
- (void)didMoveToWindow {
    %orig;
    self.minimumTrackTintColor = [LFTheme softHighlight];
    self.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.20];
    self.thumbTintColor = [LFTheme blushWhite];
    [LFTheme applyLavenderGlowToLayer:self.layer radius:6.0 opacity:0.40f];
}
%end

%hook UIProgressView
- (void)didMoveToWindow {
    %orig;
    self.progressTintColor = [LFTheme softHighlight];
    self.trackTintColor = [UIColor colorWithWhite:1.0 alpha:0.16];
}
%end

%hook UIButton
- (void)setHighlighted:(BOOL)highlighted {
    %orig;
    [LFTheme applySpringPressAnimationToView:self pressed:highlighted];
}
%end

// Typography: High-contrast italic serif for large titles, clean tracked sans for body
%hook SPTEncoreLabel
- (void)setFont:(UIFont *)font {
    if (font && font.pointSize >= 22.0) {
        %orig([LFTheme headingSerifFontOfSize:font.pointSize]);
    } else if (font) {
        %orig([LFTheme bodySansFontOfSize:font.pointSize weight:UIFontWeightRegular]);
    } else {
        %orig;
    }
}

- (void)setTextColor:(UIColor *)textColor {
    if (LFIsSpotifyGreen(textColor)) {
        textColor = [LFTheme softHighlight];
    }
    %orig(textColor);
}
%end

%hook SPTEncoreIconView
- (void)setTintColor:(UIColor *)tintColor {
    if (LFIsSpotifyGreen(tintColor)) {
        tintColor = [LFTheme softHighlight];
        [LFTheme applyLavenderGlowToLayer:self.layer radius:8.0 opacity:0.55f];
    } else if (!tintColor) {
        tintColor = [LFTheme iconInactive];
    }
    %orig(tintColor);
}
%end

// ============================================================================
// MARK: - SCREEN 1: HOME
// ============================================================================

%hook UIViewController
- (void)viewDidLoad {
    %orig;
    if (LFClassMatches(self, @"SPTHubViewController") ||
        LFClassMatches(self, @"Home_EvoPageImpl") ||
        LFClassMatches(self, @"YourLibrary")) {
        [LFTwilightBackgroundView attachToView:self.view];
    }
}
%end

// ============================================================================
// MARK: - SCREEN 2: SEARCH (Glass Pill + Lavender Inner Glow on Focus)
// ============================================================================

%hook UISearchBar
- (void)didMoveToWindow {
    %orig;
    self.searchBarStyle = UISearchBarStyleMinimal;
    self.tintColor = [LFTheme softHighlight];
    UITextField *field = self.searchTextField;
    if (field) {
        field.textColor = [LFTheme textPrimary];
        field.layer.cornerRadius = 20.0;
        field.layer.cornerCurve = kCACornerCurveContinuous;
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:20.0 heavyBlur:NO];
        [glass applyToHostView:field];
    }
}
%end

%hook UISearchTextField
- (BOOL)becomeFirstResponder {
    BOOL ok = %orig;
    LFLiquidGlassView *glass = (LFLiquidGlassView *)[self viewWithTag:kLFGlassContainerTag];
    if ([glass isKindOfClass:[LFLiquidGlassView class]]) {
        glass.showFocusGlow = YES;
    }
    return ok;
}

- (BOOL)resignFirstResponder {
    BOOL ok = %orig;
    LFLiquidGlassView *glass = (LFLiquidGlassView *)[self viewWithTag:kLFGlassContainerTag];
    if ([glass isKindOfClass:[LFLiquidGlassView class]]) {
        glass.showFocusGlow = NO;
    }
    return ok;
}
%end

// ============================================================================
// MARK: - SCREEN 3: LIBRARY (Glass Header, Chips & Playlist Table)
// ============================================================================

%hook UITableView
- (void)didMoveToWindow {
    %orig;
    if (LFClassMatches(self, @"SPTFreeTierPlaylistTableView")) {
        self.backgroundColor = [UIColor clearColor];
        self.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    }
}
%end

// ============================================================================
// MARK: - SCREEN 4: NOW PLAYING (Blurred Album Art + Purple Multiply Tint, Gradient Play)
// ============================================================================

%hook SPTNowPlayingPlayButton
- (void)layoutSubviews {
    %orig;
    LFStylePlayButtonGradient(self);
}
%end

%hook SPTNowPlayingSliderV2
- (void)didMoveToWindow {
    %orig;
    self.minimumTrackTintColor = [LFTheme softHighlight];
    self.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.18];
    self.thumbTintColor = [LFTheme blushWhite];
    [LFTheme applyLavenderGlowToLayer:self.layer radius:10.0 opacity:0.55f];
}
%end

// Apply full-bleed blurred artwork + 40% purple multiply overlay on Now Playing artwork containers
%hook UIImageView
- (void)setImage:(UIImage *)image {
    %orig(image);
    if (!image || !self.superview) return;
    if (LFClassMatches(self.superview, @"NowPlaying") &&
        self.bounds.size.width > 180.0 &&
        self.bounds.size.height > 180.0) {
        UIView *host = self.superview.superview ?: self.superview;
        UIImageView *bgArt = (UIImageView *)[host viewWithTag:kLFNowPlayingArtBgTag];
        if (!bgArt) {
            bgArt = [[UIImageView alloc] initWithFrame:host.bounds];
            bgArt.tag = kLFNowPlayingArtBgTag;
            bgArt.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            bgArt.contentMode = UIViewContentModeScaleAspectFill;
            bgArt.clipsToBounds = YES;

            UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
            blur.frame = bgArt.bounds;
            blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            [bgArt addSubview:blur];

            // 40% purple multiply tint overlay
            UIView *purpleTint = [[UIView alloc] initWithFrame:bgArt.bounds];
            purpleTint.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            purpleTint.backgroundColor = LFColorFromHex(kLFColorBgTopGlowHex, kLFNowPlayingMultiplyAlpha);
            purpleTint.layer.compositingFilter = @"multiplyBlendMode";
            [bgArt addSubview:purpleTint];

            [host insertSubview:bgArt atIndex:0];
        }
        bgArt.image = image;
    }
}
%end

// ============================================================================
// MARK: - SCREEN 5: MINI PLAYER (Floating Glass Capsule + Tinted Progress Line)
// ============================================================================

%hook SPTNowPlayingBar
- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kLFMiniPlayerCornerRadius;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
    [glass applyToHostView:self];

    // Subtle tinted lavender progress accent along the bottom edge
    UIView *line = [self viewWithTag:kLFProgressLineTag];
    if (!line) {
        line = [[UIView alloc] initWithFrame:CGRectMake(16, self.bounds.size.height - 2.0, MAX(0, self.bounds.size.width - 32), 2.0)];
        line.tag = kLFProgressLineTag;
        line.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
        line.backgroundColor = [LFTheme softHighlight];
        [LFTheme applyLavenderGlowToLayer:line.layer radius:4.0 opacity:0.65f];
        [self addSubview:line];
    }
}
%end

// ============================================================================
// MARK: - SCREEN 6: TAB BAR (Floating Glass Pill + Lavender Active Glow)
// ============================================================================

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    UITabBarAppearance *appearance = [[UITabBarAppearance alloc] init];
    [appearance configureWithTransparentBackground];
    appearance.stackedLayoutAppearance.normal.iconColor = [LFTheme iconInactive];
    appearance.stackedLayoutAppearance.normal.titleTextAttributes = @{
        NSForegroundColorAttributeName: [LFTheme textSecondary],
        NSFontAttributeName: [LFTheme bodySansFontOfSize:10.5 weight:UIFontWeightMedium]
    };
    appearance.stackedLayoutAppearance.selected.iconColor = [LFTheme softHighlight];
    appearance.stackedLayoutAppearance.selected.titleTextAttributes = @{
        NSForegroundColorAttributeName: [LFTheme softHighlight],
        NSFontAttributeName: [LFTheme bodySansFontOfSize:10.5 weight:UIFontWeightSemibold]
    };
    self.standardAppearance = appearance;
    self.scrollEdgeAppearance = appearance;
    self.tintColor = [LFTheme softHighlight];
    self.unselectedItemTintColor = [LFTheme iconInactive];

    // Inset floating glass pill
    CGRect insetBounds = CGRectInset(self.bounds, 14.0, 4.0);
    LFLiquidGlassView *glass = (LFLiquidGlassView *)[self viewWithTag:kLFGlassContainerTag];
    if (!glass) {
        glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFTabBarCornerRadius heavyBlur:YES];
        glass.frame = insetBounds;
        glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        self.backgroundColor = [UIColor clearColor];
        [self insertSubview:glass atIndex:0];
    } else {
        glass.frame = insetBounds;
    }
    [LFTheme applyLavenderGlowToLayer:self.layer radius:12.0 opacity:0.25f];
}
%end
