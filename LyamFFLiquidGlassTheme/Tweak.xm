%config(generator=internal);

#import "ThemeConstants.h"
#import <objc/runtime.h>

// ============================================================================
// MARK: - VERIFIED SPOTIFY 9.1.0 CLASS FORWARD DECLARATIONS
// ============================================================================

@interface SPTNowPlayingPlayButton : UIButton
@end

@interface SPTNowPlayingSliderV2 : UISlider
@end

@interface SPTNowPlayingBar : UIView
@end

// ============================================================================
// MARK: - SAFE HELPERS & ASSOCIATED-OBJECT GUARDS
// ============================================================================

static char kLFConfiguredKey;
static char kLFTabBarConfiguredKey;
static char kLFVCThemedKey;
static char kLFCellThemedKey;
static char kLFPlayGradKey;

static inline BOOL LFClassMatches(id obj, NSString *substring) {
    if (!obj) return NO;
    return [NSStringFromClass([obj class]) containsString:substring];
}

static inline NSString *LFRebrandText(NSString *text) {
    if (![text isKindOfClass:[NSString class]]) return text;
    if ([text isEqualToString:@"Spotify"] || [text isEqualToString:@"Spotify Free"]) {
        return kLFBrandName;
    }
    if ([text isEqualToString:@"Spotify Premium"] || [text isEqualToString:@"Get Premium"]) {
        return @"Lyam-Tify Glass";
    }
    return text;
}

static inline void LFApplyPlayButtonGradient(UIButton *button) {
    if (!button || button.bounds.size.width < 12.0 || button.bounds.size.height < 12.0) return;
    CAGradientLayer *grad = objc_getAssociatedObject(button, &kLFPlayGradKey);
    if (!grad) {
        grad = [CAGradientLayer layer];
        grad.colors = @[
            (id)[LFTheme secondaryAccent].CGColor, // #A77BD6 Orchid
            (id)[LFTheme primaryAccent].CGColor    // #7B4BC2 Violet
        ];
        grad.startPoint = CGPointMake(0.15, 0.0);
        grad.endPoint = CGPointMake(0.85, 1.0);
        [button.layer insertSublayer:grad atIndex:0];
        objc_setAssociatedObject(button, &kLFPlayGradKey, grad, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        button.backgroundColor = [UIColor clearColor];
        button.tintColor = [LFTheme textPrimary];
        [LFTheme applyLavenderGlowToLayer:button.layer radius:14.0 opacity:0.55f];
    }
    if (!CGRectEqualToRect(grad.frame, button.bounds)) {
        grad.frame = button.bounds;
        grad.cornerRadius = MIN(button.bounds.size.width, button.bounds.size.height) * 0.5;
    }
}

static inline void LFRebrandTabBarItems(UITabBar *tabBar) {
    UIImage *brandImg = [LFTheme brandIconOfSize:24.0];
    for (UITabBarItem *item in tabBar.items) {
        if ([item.title isEqualToString:@"Premium"] || [item.title isEqualToString:@"Spotify"]) {
            item.title = kLFBrandName;
            if (brandImg) {
                item.image = brandImg;
                item.selectedImage = brandImg;
            }
        }
    }
}

// ============================================================================
// MARK: - 0. GLOBAL ACCENTS, CONTROLS, HEADERS & SHEETS (ZERO HOT-PATH LOOPS)
// ============================================================================

%hook UISwitch
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.onTintColor = [LFTheme primaryAccent];
    self.thumbTintColor = [LFTheme blushWhite];
}
%end

%hook UISlider
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.minimumTrackTintColor = [LFTheme softHighlight];
    self.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.20];
    self.thumbTintColor = [LFTheme blushWhite];
}
%end

%hook UIProgressView
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.progressTintColor = [LFTheme softHighlight];
    self.trackTintColor = [UIColor colorWithWhite:1.0 alpha:0.16];
}
%end

%hook UIButton
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (LFIsSpotifyGreen(self.backgroundColor)) {
        self.backgroundColor = [LFTheme primaryAccent];
    }
    if (LFIsSpotifyGreen(self.tintColor)) {
        self.tintColor = [LFTheme secondaryAccent];
    }
}

- (void)setHighlighted:(BOOL)highlighted {
    %orig;
    [LFTheme applySpringPressAnimationToView:self pressed:highlighted];
}
%end

%hook UILabel
- (void)setText:(NSString *)text {
    %orig(LFRebrandText(text));
}

- (void)setTextColor:(UIColor *)textColor {
    if (LFIsSpotifyGreen(textColor)) {
        textColor = [LFTheme softHighlight];
    }
    %orig(textColor);
}
%end

// Navigation Headers: transparent glass that blurs scrolling content underneath
%hook UINavigationBar
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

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

// Context menus, sheets & popups: heavy blur glass + lavender border
%hook UIView
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    if (LFClassMatches(self, @"_UIContextMenuContainerView") || LFClassMatches(self, @"UIDropShadowView")) {
        objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFSheetCornerRadius heavyBlur:YES];
        glass.showFocusGlow = YES;
        [glass applyToHostView:self];
    }
}
%end

// ============================================================================
// MARK: - SCREEN 1, 2, 3 & 4: HOME, SEARCH, LIBRARY, NOW PLAYING (POST-BOOT SAFE)
// ============================================================================

%hook UIViewController
- (void)viewDidAppear:(BOOL)animated {
    %orig;
    if (objc_getAssociatedObject(self, &kLFVCThemedKey)) return;

    BOOL isHome       = LFClassMatches(self, @"HomePageHosting") || LFClassMatches(self, @"FunkisViewController") || LFClassMatches(self, @"SPTHubViewController");
    BOOL isSearch     = LFClassMatches(self, @"SearchViewController") || LFClassMatches(self, @"SearchUIContainer") || LFClassMatches(self, @"SearchResults");
    BOOL isLibrary    = LFClassMatches(self, @"YourLibraryViewController") || LFClassMatches(self, @"FolderViewController");
    BOOL isNowPlaying = LFClassMatches(self, @"NowPlayingScrollViewController") || LFClassMatches(self, @"NPVScrollViewController") || LFClassMatches(self, @"CompactNowPlaying");
    BOOL isMiniPlayer = LFClassMatches(self, @"NowPlayingBarContainerViewController") || LFClassMatches(self, @"NowPlayingBarViewController");

    if (isHome || isSearch || isLibrary || isNowPlaying) {
        objc_setAssociatedObject(self, &kLFVCThemedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [LFTwilightBackgroundView attachToView:self.view];

        // On Now Playing, add a subtle 40% purple tint overlay layer behind controls
        if (isNowPlaying) {
            UIView *tint = [[UIView alloc] initWithFrame:self.view.bounds];
            tint.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            tint.userInteractionEnabled = NO;
            tint.backgroundColor = LFColorFromHex(kLFColorBgTopGlowHex, 0.22);
            [self.view insertSubview:tint atIndex:1];
        }
    } else if (isMiniPlayer) {
        objc_setAssociatedObject(self, &kLFVCThemedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        self.view.layer.cornerRadius = kLFMiniPlayerCornerRadius;
        self.view.layer.cornerCurve = kCACornerCurveContinuous;
        self.view.clipsToBounds = YES;
        LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
        [glass applyToHostView:self.view];
    }
}
%end

%hook UICollectionView
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.backgroundColor = [UIColor clearColor];
}
%end

%hook UICollectionViewCell
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFCellThemedKey)) return;
    if (self.bounds.size.width > 60 && self.bounds.size.height >= 44 && self.bounds.size.height <= 340) {
        objc_setAssociatedObject(self, &kLFCellThemedKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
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
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.backgroundColor = [UIColor clearColor];
    self.separatorColor = [UIColor colorWithWhite:1.0 alpha:0.08];
}
%end

// ============================================================================
// MARK: - SCREEN 2: SEARCH BAR (Glass Pill + Lavender Inner Glow on Focus)
// ============================================================================

%hook UISearchBar
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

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
// MARK: - SCREEN 4: NOW PLAYING CONTROLS
// ============================================================================

%hook SPTNowPlayingPlayButton
- (void)layoutSubviews {
    %orig;
    LFApplyPlayButtonGradient(self);
}
%end

%hook SPTNowPlayingSliderV2
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    self.minimumTrackTintColor = [LFTheme softHighlight];
    self.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.18];
    self.thumbTintColor = [LFTheme blushWhite];
}
%end

// ============================================================================
// MARK: - SCREEN 5: MINI PLAYER
// ============================================================================

%hook SPTNowPlayingBar
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    self.layer.cornerRadius = kLFMiniPlayerCornerRadius;
    self.layer.cornerCurve = kCACornerCurveContinuous;
    self.clipsToBounds = YES;
    LFLiquidGlassView *glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFMiniPlayerCornerRadius heavyBlur:YES];
    [glass applyToHostView:self];
}

- (void)layoutSubviews {
    %orig;
    CGRect lineRect = CGRectMake(18, self.bounds.size.height - 2.0, MAX(0, self.bounds.size.width - 36), 2.0);
    UIView *line = [self viewWithTag:kLFProgressLineTag];
    if (!line) {
        line = [[UIView alloc] initWithFrame:lineRect];
        line.tag = kLFProgressLineTag;
        line.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleTopMargin;
        line.backgroundColor = [LFTheme softHighlight];
        [self addSubview:line];
    } else if (!CGRectEqualToRect(line.frame, lineRect)) {
        line.frame = lineRect;
    }
}
%end

// ============================================================================
// MARK: - SCREEN 6: TAB BAR (NO LAYOUT LOOP!)
// ============================================================================

%hook UITabBar
- (void)didMoveToWindow {
    %orig;
    if (!self.window || objc_getAssociatedObject(self, &kLFTabBarConfiguredKey)) return;
    objc_setAssociatedObject(self, &kLFTabBarConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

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

    LFRebrandTabBarItems(self);
}

- (void)setItems:(NSArray<UITabBarItem *> *)items animated:(BOOL)animated {
    %orig;
    LFRebrandTabBarItems(self);
}

- (void)layoutSubviews {
    %orig;
    CGRect insetBounds = CGRectInset(self.bounds, 12.0, 2.0);
    LFLiquidGlassView *glass = (LFLiquidGlassView *)[self viewWithTag:kLFGlassContainerTag];
    if (!glass) {
        glass = [[LFLiquidGlassView alloc] initWithCornerRadius:kLFTabBarCornerRadius heavyBlur:YES];
        glass.frame = insetBounds;
        [self insertSubview:glass atIndex:0];
    } else if (!CGRectEqualToRect(glass.frame, insetBounds)) {
        glass.frame = insetBounds;
    }
}
%end
