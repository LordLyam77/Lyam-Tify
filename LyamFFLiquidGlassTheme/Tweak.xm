%config(generator=internal);

#import "ThemeConstants.h"
#import <objc/runtime.h>

// ============================================================================
// MARK: - SPOTIFY 9.1.0 / EEVEE CLASS FORWARD DECLARATIONS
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

// ============================================================================
// MARK: - HELPERS
// ============================================================================

static inline BOOL LFClassMatches(id obj, NSString *substring) {
    if (!obj) return NO;
    return [NSStringFromClass([obj class]) containsString:substring];
}

static inline NSString *LFRebrandText(NSString *text) {
    if (!text) return nil;
    if ([text isEqualToString:@"Spotify"] || [text isEqualToString:@"Spotify Free"]) {
        return kLFBrandName;
    }
    if ([text isEqualToString:@"Spotify Premium"] || [text isEqualToString:@"Get Premium"]) {
        return @"Lyam-Tify Glass";
    }
    return text;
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
    [LFTheme applyLavenderGlowToLayer:button.layer radius:16.0 opacity:0.60f];
}

// ============================================================================
// MARK: - 0. GLOBAL ACCENTS, CONTROLS, HEADERS & SHEETS
// ============================================================================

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

    // Context menus, sheets & popups: heavy blur glass + lavender border
    if (LFClassMatches(self, @"_UIContextMenuContainerView") || LFClassMatches(self, @"UIDropShadowView")) {
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFSheetCornerRadius heavyBlur:YES];
        glass.showFocusGlow = YES;
        [glass applyToHostView:self];
    }
    // Mini Player container
    else if (LFClassMatches(self, @"NowPlayingBarContainer")) {
        self.layer.cornerRadius = kLFMiniPlayerCornerRadius;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = YES;
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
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

// Toggles, Sliders & Progress Bars (no giant shadow blobs on UISlider!)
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

// Typography & Rebrand Labels
%hook UILabel
- (void)setText:(NSString *)text {
    %orig(LFRebrandText(text));
}
%end

%hook SPTEncoreLabel
- (void)setText:(NSString *)text {
    %orig(LFRebrandText(text));
}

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
    } else if (!tintColor) {
        tintColor = [LFTheme iconInactive];
    }
    %orig(tintColor);
}

- (void)setImage:(UIImage *)image {
    NSString *acc = self.accessibilityIdentifier ?: self.accessibilityLabel ?: @"";
    if ([acc.lowercaseString containsString:@"spotify"] && [acc.lowercaseString containsString:@"logo"]) {
        UIImage *brand = [LFTheme brandIconOfSize:MAX(26.0, self.bounds.size.height)];
        if (brand) {
            %orig(brand);
            return;
        }
    }
    %orig(image);
}
%end

// ============================================================================
// MARK: - SCREEN 1 & 3: HOME + LIBRARY + HUB PAGES (TWILIGHT SKY + GLASS CARDS)
// ============================================================================

%hook UIViewController
- (void)viewDidLoad {
    %orig;
    if (LFClassMatches(self, @"SPTHubViewController") ||
        LFClassMatches(self, @"Home") ||
        LFClassMatches(self, @"Search") ||
        LFClassMatches(self, @"YourLibrary") ||
        LFClassMatches(self, @"Playlist") ||
        LFClassMatches(self, @"NowPlaying")) {
        [LFTwilightBackgroundView attachToView:self.view];
    }
}
%end

// Lightweight 120fps glass tint on collection/table cells (no stacked blurs!)
%hook UICollectionView
- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        self.backgroundColor = [UIColor clearColor];
    }
}
%end

%hook UICollectionViewCell
- (void)layoutSubviews {
    %orig;
    if (self.bounds.size.width > 60 && self.bounds.size.height >= 44 && self.bounds.size.height <= 340) {
        self.contentView.backgroundColor = [UIColor colorWithWhite:1.0 alpha:kLFGlassFillAlphaMin];
        self.contentView.layer.cornerRadius = kLFCardCornerRadius;
        self.contentView.layer.cornerCurve = kCACornerCurveContinuous;
        self.contentView.layer.borderWidth = 0.5;
        self.contentView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.18].CGColor;
        self.contentView.clipsToBounds = YES;
    }
}
%end

%hook UITableView
- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        self.backgroundColor = [UIColor clearColor];
        self.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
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
        field.clipsToBounds = YES;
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
}
%end

%hook UIImageView
- (void)setImage:(UIImage *)image {
    // Rebrand any Spotify logo imageView
    NSString *acc = self.accessibilityIdentifier ?: self.accessibilityLabel ?: @"";
    if ([acc.lowercaseString containsString:@"spotify"] && [acc.lowercaseString containsString:@"logo"]) {
        UIImage *brand = [LFTheme brandIconOfSize:MAX(26.0, self.bounds.size.height)];
        if (brand) {
            %orig(brand);
            return;
        }
    }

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
// MARK: - SCREEN 5: MINI PLAYER (Floating Glass Capsule + Clean Bottom Line)
// ============================================================================

%hook SPTNowPlayingBar
- (void)layoutSubviews {
    %orig;
    self.layer.cornerRadius = kLFMiniPlayerCornerRadius;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.clipsToBounds = YES;

    LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
    [glass applyToHostView:self];

    // Clean 2pt lavender accent line tucked neatly at the very bottom
    UIView *line = [self viewWithTag:kLFProgressLineTag];
    if (!line) {
        line = [[UIView alloc] initWithFrame:CGRectMake(18, self.bounds.size.height - 2.0, MAX(0, self.bounds.size.width - 36), 2.0)];
        line.tag = kLFProgressLineTag;
        line.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
        line.backgroundColor = [LFTheme softHighlight];
        [self addSubview:line];
    } else {
        line.frame = CGRectMake(18, self.bounds.size.height - 2.0, MAX(0, self.bounds.size.width - 36), 2.0);
    }
}
%end

// ============================================================================
// MARK: - SCREEN 6: TAB BAR (Transparent Backdrop + Floating Glass Pill + Brand Tab)
// ============================================================================

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    // Strip opaque default bar background so only our floating glass pill shows
    self.backgroundImage = [UIImage new];
    self.shadowImage = [UIImage new];
    self.backgroundColor = [UIColor clearColor];
    self.translucent = YES;

    UITabBarAppearance *appearance = [[UITabBarAppearance alloc] init];
    [appearance configureWithTransparentBackground];
    appearance.backgroundColor = [UIColor clearColor];
    appearance.shadowColor = [UIColor clearColor];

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

    // Rebrand the Premium tab to "Lyam-Tify" with the custom logo icon
    for (UITabBarItem *item in self.items) {
        if ([item.title isEqualToString:@"Premium"] || [item.title isEqualToString:@"Spotify"]) {
            item.title = kLFBrandName;
            UIImage *brandImg = [LFTheme brandIconOfSize:24.0];
            if (brandImg) {
                item.image = brandImg;
                item.selectedImage = brandImg;
            }
        }
    }

    // Floating glass pill inset from screen edges
    CGRect insetBounds = CGRectInset(self.bounds, 12.0, 2.0);
    LFLiquidGlassView *glass = (LFLiquidGlassView *)[self viewWithTag:kLFGlassContainerTag];
    if (!glass) {
        glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFTabBarCornerRadius heavyBlur:YES];
        glass.frame = insetBounds;
        glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [self insertSubview:glass atIndex:0];
    } else {
        glass.frame = insetBounds;
    }
}
%end
