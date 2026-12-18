#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>

#define OffsetValue(value, offset) (value + offset)
#define CGRectSetY(rect, y) CGRectMake(rect.origin.x, y, rect.size.width, rect.size.height)
#define CGRectOffsetY(rect, y) CGRectMake(rect.origin.x, rect.origin.x + y, rect.size.width, rect.size.height)
#define SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(n)  ([[[UIDevice currentDevice] systemVersion] compare:n options:NSNumericSearch] != NSOrderedAscending)
#define SYSTEM_VERSION_LESS_THAN(n)                 ([[[UIDevice currentDevice] systemVersion] compare:n options:NSNumericSearch] == NSOrderedAscending)

static CFStringRef const kLittle16PreferencesDomain = CFSTR("com.zorth64.little16");
static CFStringRef const kLittle16PreferencesChangedNotification = CFSTR("com.zorth64.little16/preferences.changed");

static BOOL enabled = YES;
static BOOL modernGesturesEnabled = YES;
static BOOL fixLockScreenLayout = YES;
static BOOL quickActionsEnabled = YES;
static BOOL hideBackNavigationEnabled = YES;
static BOOL hideBatteryPercentage = YES;
static BOOL fakeIslandEnabled = YES;
static BOOL roundedCornersEnabled = YES;
static CGFloat roundedCornerRadius = 30.0;
static BOOL fixHomeScreenLayout = YES;
static BOOL reachabilityEnabled = YES;
static CGFloat reachabilitySwipeHeight = 80.0;
static BOOL iPadSwitcherEnabled = YES;
static BOOL floatingDockEnabled = YES;
static BOOL floatingDockLibrary = NO;
static BOOL floatingDockRecents = NO;
static NSInteger numberOfRecentsOnDock = 3;
static NSInteger numberOfIconsOnDock = 4;
static BOOL hideDockBG = NO;
static BOOL hideDockSeparator = NO;
static BOOL showDockInApps = NO;
static BOOL showDockOnAppSwitcher = NO;
static BOOL controlCenterGesture = YES;

static BOOL ReadBoolPreference(CFStringRef key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    BOOL result = [(__bridge id)value boolValue];
    CFRelease(value);
    return result;
}

static NSInteger ReadIntegerPreference(CFStringRef key, NSInteger fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    NSInteger result = [(__bridge id)value integerValue];
    CFRelease(value);
    return result;
}

static CGFloat ReadFloatPreference(CFStringRef key, CGFloat fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    CGFloat result = [(__bridge id)value doubleValue];
    CFRelease(value);
    return result;
}

static void ReloadPreferences(void) {
    enabled = ReadBoolPreference(CFSTR("enabled"), YES);
    modernGesturesEnabled = ReadBoolPreference(CFSTR("modernGesturesEnabled"), YES);
    fixLockScreenLayout = ReadBoolPreference(CFSTR("fixLockScreenLayout"), YES);
    quickActionsEnabled = ReadBoolPreference(CFSTR("quickActionsEnabled"), YES);
    hideBackNavigationEnabled = ReadBoolPreference(CFSTR("hideBackNavigationEnabled"), YES);
	hideBatteryPercentage = ReadBoolPreference(CFSTR("hideBatteryPercentage"), YES);
    fakeIslandEnabled = ReadBoolPreference(CFSTR("fakeIslandEnabled"), YES);
    roundedCornersEnabled = ReadBoolPreference(CFSTR("roundedCornersEnabled"), YES);
    roundedCornerRadius = ReadFloatPreference(CFSTR("roundedCornerRadius"), 30.0);
    fixHomeScreenLayout = ReadBoolPreference(CFSTR("fixHomeScreenLayout"), YES);
    reachabilityEnabled = ReadBoolPreference(CFSTR("reachabilityEnabled"), YES);
    reachabilitySwipeHeight = ReadFloatPreference(CFSTR("reachabilitySwipeHeight"), 80.0);
    iPadSwitcherEnabled = ReadBoolPreference(CFSTR("iPadSwitcherEnabled"), YES);
    floatingDockEnabled = ReadBoolPreference(CFSTR("floatingDockEnabled"), YES);
	floatingDockLibrary = ReadBoolPreference(CFSTR("floatingDockLibrary"), NO);
	floatingDockRecents = ReadBoolPreference(CFSTR("floatingDockRecents"), NO);
	numberOfRecentsOnDock = ReadIntegerPreference(CFSTR("numberOfRecentsOnDock"), 3);
	numberOfIconsOnDock = ReadIntegerPreference(CFSTR("numberOfIconsOnDock"), 4);
	hideDockBG = ReadBoolPreference(CFSTR("hideDockBG"), NO);
	hideDockSeparator = ReadBoolPreference(CFSTR("hideDockSeparator"), NO);
	showDockInApps = ReadBoolPreference(CFSTR("showDockInApps"), NO);
	showDockOnAppSwitcher = ReadBoolPreference(CFSTR("showDockOnAppSwitcher"), NO);
    controlCenterGesture = ReadBoolPreference(CFSTR("controlCenterGesture"), YES);
}

static void Little16PreferencesChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    ReloadPreferences();
}

%group MainGroup

%hook SBHomeGestureSettings
- (bool)isHomeGestureEnabled {
    return modernGesturesEnabled ? YES : %orig;
}
%end

%hook BSPlatform
- (NSInteger)homeButtonType {
	return modernGesturesEnabled ? 2 : %orig;
}
%end

@interface CSProminentDisplayViewController : UIViewController
-(UIColor *)textColor;
@end

%hook CSProminentLayoutController
- (double)subtitleElementBoundingTopY {
	return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, -34) : %orig;
}
- (double)timeElementBoundingTopY {
	return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, -12) : %orig;
}
- (double)complicationElementBoundingTopY {
	return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, 86) : %orig;
}
+(double)leadingPortraitLayoutInset {
    return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, 26) : %orig;
}
%end

%hook CSGraphicComplicationLayoutProvider
+(double)complicationEdgeInset {
	return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, 6) : %orig;
}
+(double)interComplicationSpacingExcludingInnerInset {
	return modernGesturesEnabled && fixLockScreenLayout ? OffsetValue(%orig, 17) : %orig;
}
%end

@interface UIScreen (Private)
@property (atomic, assign, readonly) NSUInteger screenSizeCategory;
@end

%hook SBHDefaultIconListLayoutProvider
-(NSUInteger)screenType {
    return modernGesturesEnabled ? UIScreen.mainScreen.screenSizeCategory - 1 : %orig;
}
%end

%hook CSQuickActionsViewController
+ (BOOL)deviceSupportsButtons {
 	return quickActionsEnabled ? YES : %orig;
}
%end

@interface CSQuickActionsView : UIView
- (UIEdgeInsets)_buttonOutsets;
@property (nonatomic, retain) UIControl *flashlightButton; 
@property (nonatomic, retain) UIControl *cameraButton;
@end

%hook CSQuickActionsView
- (BOOL)_prototypingAllowsButtons {
    return quickActionsEnabled ? YES : %orig;
}
- (void)_layoutQuickActionButtons {
    if (!(quickActionsEnabled)) {
        %orig;
        return;
    }
    CGRect const screenBounds = [UIScreen mainScreen].bounds;
    int const y = screenBounds.size.height - 90 - [self _buttonOutsets].top;

    [self flashlightButton].frame = CGRectMake(46, y, 50, 50);
    [self cameraButton].frame = CGRectMake(screenBounds.size.width - 96, y, 50, 50);
}
%end

%hook _UIStatusBarData
-(void)setBackNavigationEntry:(id)arg1 {
    if (hideBackNavigationEnabled) {
        return;
    }
    %orig;
}
%end

static CGFloat currentWidth = 156;
static UIColor *iconColor = [UIColor whiteColor];

%hook CSProminentDisplayViewController
-(void)setTextColor:(UIColor *)color {
	%orig(color);
	
	iconColor = color;
}
%end

@interface IslandIconView: UIView
- (void)fadeOut;
- (void)fadeIn;
@end

@implementation IslandIconView {
    UIImageView *iconTinted;
	UIImageView *iconWhite;
}
- (instancetype)init {
	self = [super initWithFrame:CGRectMake(10, 8, 14, 14)];
	if (self) {
		iconTinted = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 14, 14)];
		iconTinted.image = [UIImage systemImageNamed:@"lock.fill"];
		iconTinted.tintColor = iconColor;
		[self addSubview:iconTinted];
		
		iconWhite = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 14, 14)];
		iconWhite.image = [UIImage systemImageNamed:@"lock.fill"];
		iconWhite.tintColor = [UIColor whiteColor];
		iconWhite.alpha = 0.7;
		[self addSubview:iconWhite];
	}
	return self;
}
- (void)fadeOut {
	[UIView animateWithDuration:0.45
                          delay:0.1
                        options:UIViewAnimationOptionCurveLinear
                     animations:^{
	    self.alpha = 0.0;
	} completion:nil];
}
- (void)fadeIn {
	self.alpha = 0.8;
}
@end

@interface IslandContainerView : UIView
@end

@implementation IslandContainerView
- (instancetype)init {
	self = [super initWithFrame:CGRectZero];
	if (self) {
		self.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.1];
		self.layer.cornerCurve = kCACornerCurveContinuous;
		self.clipsToBounds = YES;
	}
	return self;
}
@end

@interface FakeIslandView : UIView
- (void)animateToWidth:(CGFloat)newWidth;
- (void)expandWidth;
@end

@implementation FakeIslandView
- (instancetype)init {
    self = [super initWithFrame:CGRectMake(0, 0, 156, 32)];
    if (self) {
        self.backgroundColor = [UIColor blackColor];
        self.layer.cornerRadius = 16;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.clipsToBounds = YES;
    }
    return self;
}
- (void)animateToWidth:(CGFloat)newWidth {
    currentWidth = newWidth;
	
	UIView *root = self.superview.superview;

    [UIView animateWithDuration:0.4
                          delay:0.5
                        options:UIViewAnimationOptionCurveEaseInOut
                     animations:^{

        [root setNeedsLayout];
        [root layoutIfNeeded];

    } completion:nil];
}
- (void)expandWidth {
	currentWidth = 156.0;
	
    UIView *root = self.superview.superview;

    [root setNeedsLayout];
    [root layoutIfNeeded];
}
@end

static FakeIslandView *island = nil;
static IslandIconView *iconView = nil;

@interface _UIRootWindow : UIView
@property (setter=_setContinuousCornerRadius:, nonatomic) double _continuousCornerRadius;
@end

%hook _UIRootWindow
-(void)layoutSubviews {
    %orig;
    if (roundedCornersEnabled) {
        self.clipsToBounds = YES;
        self._continuousCornerRadius = roundedCornerRadius;
    }

	static IslandContainerView *container = nil;

    if (!(modernGesturesEnabled && fakeIslandEnabled)) {
        container.hidden = YES;
        return;
    }
	
    if (!container) {
        container = [[IslandContainerView alloc] init];
        [self addSubview:container];
    }

    container.hidden = NO;

    if (!island) {
		currentWidth = 156.0;
        island = [[FakeIslandView alloc] init];
        [container addSubview:island];
    }
	
	if (!iconView) {
		iconView = [[IslandIconView alloc] init];
		[island addSubview:iconView];
	}
	
	CGFloat border = 2.0;
    CGFloat width = currentWidth;
    CGFloat height = 32;

    container.frame = CGRectMake(
        (self.bounds.size.width - (width + border*2)) / 2,
        6,
        width + border*2,
        height + border*2
    );

    container.layer.cornerRadius = (height + border*2) / 2.0;

    island.frame = CGRectMake(
        border,
        border,
        width,
        height
    );
	
    return;
}
%end

@interface SBDashBoardLockScreenEnvironment : NSObject
- (void)handleBiometricEvent:(unsigned long long)event;
@end

%hook SBDashBoardLockScreenEnvironment
- (void)handleBiometricEvent:(unsigned long long)event{
    %orig;

	if (!(modernGesturesEnabled && fakeIslandEnabled) || !island) {
		return;
	} else {
		switch (event) {
			case 1:
				break;
			
			case 3:
				break;
			
			case 4:
			    [iconView fadeOut];
				[island animateToWidth:110.0];
				break;
			
			case 2:
				break;
			
			default:
				break;		
		}
    }
}
%end

@interface SBBacklightController : NSObject
+ (id)sharedInstance;
- (BOOL)screenIsOn;
@end

%hook SBLockScreenManager
-(void)_authenticationStateChanged:(id)arg1 {
    %orig;

    if (!(modernGesturesEnabled && fakeIslandEnabled)) {
        return;
    }
	
	BOOL isScreenOn = [[%c(SBBacklightController) sharedInstance] screenIsOn];

    if (!isScreenOn) {
        [island expandWidth];
		[iconView fadeIn];
    }
}
%end

%hook SBReachabilityBackgroundView
- (double)_displayCornerRadius {
    return roundedCornersEnabled ? roundedCornerRadius : %orig;
}
%end

@interface SBMainSwitcherControllerCoordinator : UIViewController
+ (id)sharedInstance;
- (bool)isAnySwitcherVisible;
@end

@interface SBMainSwitcherViewController : UIViewController
+ (id)sharedInstance;
- (bool)isMainSwitcherVisible;
- (bool)isAnySwitcherVisible;
- (bool)isSlideOverSwitcherVisible;
@end

%hook SBFluidSwitcherViewController
- (BOOL)isFloatingDockGesturePossible {
	return floatingDockEnabled && showDockInApps ? YES : NO;
}
- (BOOL)isFloatingDockSupported {
    if (@available(iOS 16.0, *)) {
        if ([[%c(SBMainSwitcherControllerCoordinator) sharedInstance] isAnySwitcherVisible]) {
			return floatingDockEnabled && showDockInApps && !showDockOnAppSwitcher ? NO : YES;
        }
    } else {
        if ([[%c(SBMainSwitcherViewController) sharedInstance] isMainSwitcherVisible]) {
			return floatingDockEnabled && showDockInApps && !showDockOnAppSwitcher ? NO : YES;
        }
    }
	return showDockInApps ? YES : NO;
}
- (double)displayCornerRadius {
	return roundedCornersEnabled ? roundedCornerRadius : %orig;
}
%end

@interface SBFloatingDockPlatterView : UIView
@property (nonatomic) UIView *backgroundView;
@end

@interface SBIconListView : UIView
@property (nonatomic) NSString *iconLocation;
@end

@interface SBFloatingDockController : NSObject
-(BOOL)_canPresentFloatingDock;
-(void)_dismissFloatingDockIfPresentedAnimated:(BOOL)arg1 completionHandler:(/*^block*/id)arg2;
-(void)_presentFloatingDockIfDismissedAnimated:(BOOL)arg1 completionHandler:(/*^block*/id)arg2;
@end

@interface SBFloatingDockBehaviorAssertion : NSObject
@property (nonatomic,readonly) unsigned long long level;
@property (nonatomic, readonly) SBFloatingDockController *floatingDockController;
-(id)initWithFloatingDockController:(SBFloatingDockController *)arg1 visibleProgress:(double)arg2 animated:(BOOL)arg3 gesturePossible:(BOOL)arg4 atLevel:(unsigned long long)arg5 reason:(id)arg6 withCompletion:(/*^block*/id)arg7;
@end

@interface SBHomeScreenViewController : UIViewController
@property (nonatomic) SBFloatingDockBehaviorAssertion *homeScreenFloatingDockAssertion;
@end

@interface SBIconController : UIViewController
+ (id)sharedInstance;
@property (nonatomic, readonly) SBFloatingDockController *floatingDockController;
@property (nonatomic) SBHomeScreenViewController *parentViewController;
@end

@interface SBBestAppSuggestion : NSObject
- (BOOL)isHandoff;
@end

@interface SBFloatingDockSuggestionsModel : NSObject
@property (nonatomic,readonly) SBBestAppSuggestion * currentAppSuggestion;
-(void)_reloadRecentsAndSuggestions;
@end

@interface SpringBoard : UIApplication
-(BOOL)isShowingHomescreen;
@end

static void showDock() {
    if (@available(iOS 16.0, *)) {
        [[[((SBHomeScreenViewController *)[[%c(SBIconController) sharedInstance] parentViewController]) homeScreenFloatingDockAssertion] floatingDockController] _presentFloatingDockIfDismissedAnimated:YES completionHandler:nil];
    } else {
        [[[%c(SBIconController) sharedInstance] floatingDockController] _presentFloatingDockIfDismissedAnimated:YES completionHandler:nil];
    }
}

static void hideDock() {
    if (@available(iOS 16.0, *)) {
        if (![((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen]) [[[((SBHomeScreenViewController *)[[%c(SBIconController) sharedInstance] parentViewController]) homeScreenFloatingDockAssertion] floatingDockController] _dismissFloatingDockIfPresentedAnimated:YES completionHandler:nil];
    } else {
        if (![((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen]) [[[%c(SBIconController) sharedInstance] floatingDockController] _dismissFloatingDockIfPresentedAnimated:YES completionHandler:nil];
    }
}

%hook SBMainSwitcherControllerCoordinator
-(void)layoutStateTransitionCoordinator:(id)arg1 transitionDidBeginWithTransitionContext:(id)arg2 {
    %orig;
    if (floatingDockEnabled && !showDockOnAppSwitcher) {
        if ([((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen] && ![[%c(SBMainSwitcherControllerCoordinator) sharedInstance] isAnySwitcherVisible]) showDock();
        if (![((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen] && [[%c(SBMainSwitcherControllerCoordinator) sharedInstance] isAnySwitcherVisible]) hideDock();
    }
}
%end

%hook SBMainSwitcherViewController
-(void)layoutStateTransitionCoordinator:(id)arg1 transitionDidBeginWithTransitionContext:(id)arg2 {
    %orig;
    if (floatingDockEnabled && !showDockOnAppSwitcher) {
        if ([((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen] && ![[%c(SBMainSwitcherViewController) sharedInstance] isMainSwitcherVisible]) showDock();
        if (![((SpringBoard *)[%c(SpringBoard) sharedApplication]) isShowingHomescreen] && [[%c(SBMainSwitcherViewController) sharedInstance] isMainSwitcherVisible]) hideDock();
    }
}
%end

%hook _UIStatusBarVisualProvider_iOS
+ (Class)class {
    return modernGesturesEnabled ? %c(_UIStatusBarVisualProvider_Split828) : %orig;
}
+(double)cornerRadius {
	return 30.0;
}
%end

%hook _UIStatusBarVisualProvider_FixedSplit
+(double)height {
	return modernGesturesEnabled ? 20 : %orig;
}
+(CGSize)notchSize {
	CGSize size = %orig;
	if (!(modernGesturesEnabled)) {
		return size;
	}
	size.width -= 30;
	size.height -= 10;
	return size;
}
-(NSDirectionalEdgeInsets)leadingEdgeInsets {
    NSDirectionalEdgeInsets insets = %orig;
	if (!(modernGesturesEnabled)) {
		return insets;
	}
	insets.top += 5.0;
	insets.bottom -= 5.0;
	// insets.leading += 15.0;
	// insets.trailing -= 15.0;
	return insets;
}
-(NSDirectionalEdgeInsets)trailingEdgeInsets {
    NSDirectionalEdgeInsets insets = %orig;
	if (!(modernGesturesEnabled)) {
		return insets;
	}
	insets.top += 5.0;
	insets.bottom -= 5.0;
	// insets.leading = 5.0;
	// insets.trailing = 21.0;
	return insets;
}
// +(NSDirectionalEdgeInsets)edgeInsets {
//     NSDirectionalEdgeInsets insets = %orig;
// 	insets.leading = 17.0;
// 	insets.trailing = 17.0;
// 	return insets;
// }
// +(double)referenceScreenScale {
// 	return %orig + 5;
// }
%end

%hook _UIStatusBarVisualProvider_Split828
+(double)leadingCenteringOffset {
	return modernGesturesEnabled ? %orig + 26.0 : %orig;
}
+(double)pillCenteringOffset {
	return modernGesturesEnabled ? %orig - 20.0 : %orig;
}
%end

%hook SBIconListGridLayoutConfiguration
- (UIEdgeInsets)portraitLayoutInsets { 
    UIEdgeInsets const x = %orig;
	if (!(modernGesturesEnabled && fixHomeScreenLayout)) {
		return x;
	}
	NSUInteger const countRows = MSHookIvar<NSUInteger>(self, "_numberOfPortraitRows");
    if (countRows < 4) {
        return x;
    }
    return UIEdgeInsetsMake(x.top+19, x.left, x.bottom-10, x.right);
    // return UIEdgeInsetsMake(x.top+10, x.left, x.bottom-8, x.right);
}
- (unsigned long long)numberOfPortraitColumns {
    unsigned long long x = %orig;
	NSUInteger const countRows = MSHookIvar<NSUInteger>(self, "_numberOfPortraitRows");
    if (countRows == 1 && x == 4) {
        return numberOfIconsOnDock;
    }
    return x;
}
%end

%hook SBIconListView
- (unsigned long long)maximumIconCount {
    if ([self.iconLocation isEqual:@"SBIconLocationDock" ]) {
        return numberOfIconsOnDock;
    }
    return %orig;
}
%end

%hook SBTodayViewController
-(UIEdgeInsets)_effectiveLayoutInsets {
	UIEdgeInsets insets = %orig;
	if (!(modernGesturesEnabled && fixHomeScreenLayout)) {
		return insets;
	}
	insets.top -= 29;
	// insets.top -= 18.5;
	return insets;
}
%end

// %hook UIWindow
// - (UIEdgeInsets)safeAreaInsets {
//     UIEdgeInsets orig = %orig;
//     orig.top = -40;
//     return orig;
// }
// %end

%hook SBReachabilitySettings
- (void)setSystemWideSwipeDownHeight:(double) systemWideSwipeDownHeight { 
    %orig(modernGesturesEnabled && reachabilityEnabled ? reachabilitySwipeHeight : systemWideSwipeDownHeight);
}
%end

%hook SBAppSwitcherSettings
-(void)setSwitcherStyle:(NSInteger)arg1 {
    return %orig(iPadSwitcherEnabled ? 2 : arg1);
}
%end

%hook SBFloatingDockController
+ (BOOL)isFloatingDockSupported {
	return floatingDockEnabled ? YES : %orig;
}
%end

%hook SBFloatingDockPlatterView
- (void)setBackgroundView:(id)arg1 {
	%orig;
	if (floatingDockEnabled && hideDockBG) {
		self.backgroundView.hidden = YES;
	}
}
%end

%hook SBDockView
-(void)setBackgroundAlpha:(double)arg1 {
	%orig(!floatingDockEnabled && hideDockBG ? 0 : arg1);
}
%end

%hook SBFloatingDockView
- (void)updateDividerVisualStyling {
    if (floatingDockEnabled && hideDockSeparator) return;
    %orig;
}
%end

%hook SBFloatingDockDefaults
- (void)setRecentsEnabled:(BOOL)arg1 {
    %orig(floatingDockEnabled && floatingDockRecents ? YES : NO);
}
- (BOOL)recentsEnabled {
    return floatingDockEnabled && floatingDockRecents ? YES : NO;
}
- (void)setAppLibraryEnabled:(BOOL)arg1 {
	%orig(floatingDockEnabled && floatingDockLibrary ? YES : NO);
}
- (BOOL)appLibraryEnabled {
    return floatingDockEnabled && floatingDockLibrary ? YES : NO;
}
%end

%hook CSCombinedListViewController
- (UIEdgeInsets)_listViewDefaultContentInsets {
    UIEdgeInsets orig = %orig;
	if (!(controlCenterGesture)) {
		return orig;
	}

    orig.top -= 20;
    return orig;
}
%end

%hook CCUIHeaderPocketView
- (void)setFrame:(CGRect)frame {
    %orig(controlCenterGesture ? CGRectSetY(frame, frame.origin.y) : frame);
}
- (void)setCompactScaleTransform:(CGAffineTransform)arg1 {
    %orig;
}
%end

%hook CCSControlCenterDefaults
- (unsigned long long)_defaultPresentationGesture {
    return controlCenterGesture ? 1 : %orig;
}
%end

%hook SBControlCenterController
- (unsigned long long)presentingEdge {
    return controlCenterGesture ? 1 : %orig;
}
%end

@interface _UIBatteryView : UIView
@property (readonly, nonatomic, getter=isLowBattery) BOOL lowBattery;
@property (retain, nonatomic) UIImageView *ampereImageView;
@property (retain, nonatomic) UILabel *percentageLabel;
@property (retain, nonatomic) CALayer *fillLayer;
@property (retain, nonatomic) CALayer *pinLayer; 
@property (retain, nonatomic) CALayer *bodyLayer;
@property (readonly, nonatomic) CAShapeLayer *bodyShapeLayer;
@property (copy, nonatomic) UIColor *pinColor;
@property (copy, nonatomic) UIColor *bodyColor;
@property (nonatomic) CGFloat pinColorAlpha; 
@property (nonatomic) CGFloat bodyColorAlpha;
@property (nonatomic) CGFloat chargePercent;
@property (nonatomic) BOOL saverModeActive;
@property (nonatomic) NSInteger chargingState;
@property (nonatomic) NSInteger iconSize;
- (CGRect)_bodyRectForTraitCollection:(id)arg0;
- (struct CGRect )_updateBodyLayers;
- (id)_batteryFillColor;
- (id)_batteryTextColor;
- (id)_batteryUnfilledColor;
- (void)_updateBatteryFillColor;
- (void)_updatePercentage;
- (void)_updatePercentageFont;
-(BOOL)_shouldShowBolt;
- (id)initWithSizeCategory:(NSInteger)arg0;
@end

@interface _UIStaticBatteryView : _UIBatteryView
- (void)setShowsPercentage:(BOOL)arg0;
@end

%end

%group Battery16
%hook BCUIRowView
- (void)_configurePercentChargeLabelIfNecessary {
	if (!hideBatteryPercentage) {
		%orig;
	}
}
%end

%hook _UIStatusBarDataBatteryEntry
- (NSString *)detailString {
	return hideBatteryPercentage ? @"" : %orig;
}
%end

%hook _UIStatusBarStringView  
- (void)setText:(NSString *)text {
	if (hideBatteryPercentage && [text containsString:@"%"]) 
      return;
    else 
       %orig(text);
}     
%end

%hook _UIStaticBatteryView
- (void)setShowsPercentage:(BOOL)arg0 {
	%orig(hideBatteryPercentage ? YES : arg0);
}
- (void)_createFillLayer {
	%orig;
	if(hideBatteryPercentage)
		[self setShowsPercentage:YES];
}
%end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(UIApplication *)application {
    %orig;
    ReloadPreferences();
}
%end
%end

%group Recents16
%hook SBFloatingDockSuggestionsModel
- (id)initWithMaximumNumberOfSuggestions:(NSUInteger)arg1 iconController:(id)arg2 recentsController:(id)arg3 recentsDataStore:(id)arg4 recentsDefaults:(id)arg5 floatingDockDefaults:(id)arg6 appSuggestionManager:(id)arg7 applicationController:(id)arg8 {
    return %orig((floatingDockEnabled ? numberOfRecentsOnDock : arg1),arg2,arg3,arg4,arg5,arg6,arg7,arg8);
}
-(unsigned long long)maxSuggestions {
    return floatingDockEnabled ? numberOfRecentsOnDock : %orig;
}
%end

%hook SBFloatingDockSuggestionsViewController
-(id)initWithNumberOfRecents:(unsigned long long)arg1 iconController:(id)arg2 applicationController:(id)arg3 layoutStateTransitionCoordinator:(id)arg4 suggestionsModel:(id)arg5 iconViewProvider:(id)arg6 {
    return %orig((floatingDockEnabled ? numberOfRecentsOnDock : arg1),arg2,arg3,arg4,arg5,arg6);
}
%end
%end

%group Recents15
%hook SBFloatingDockSuggestionsModel
-(id)initWithMaximumNumberOfSuggestions:(unsigned long long)arg1 iconController:(id)arg2 recentsController:(id)arg3 recentsDataStore:(id)arg4 recentsDefaults:(id)arg5 floatingDockDefaults:(id)arg6 appSuggestionManager:(id)arg7 analyticsClient:(id)arg8 applicationController:(id)arg9 {
    return %orig((floatingDockEnabled ? numberOfRecentsOnDock : arg1),arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9);
}
-(unsigned long long)maxSuggestions {
    return floatingDockEnabled ? numberOfRecentsOnDock : %orig;
}
%end

%hook SBFloatingDockSuggestionsViewController
-(id)initWithNumberOfRecents:(unsigned long long)arg1 iconController:(id)arg2 applicationController:(id)arg3 layoutStateTransitionCoordinator:(id)arg4 suggestionsModel:(id)arg5 iconViewProvider:(id)arg6 {
    return %orig((floatingDockEnabled ? numberOfRecentsOnDock : arg1),arg2,arg3,arg4,arg5,arg6);
}
%end
%end

%ctor {
    ReloadPreferences();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, Little16PreferencesChanged, kLittle16PreferencesChangedNotification, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
	
	if (enabled) %init(MainGroup);
	
	if (enabled && SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(@"16.0")) %init(Battery16);
	if (enabled && SYSTEM_VERSION_GREATER_THAN_OR_EQUAL_TO(@"16.0")) %init(Recents16);
    if (enabled && SYSTEM_VERSION_LESS_THAN(@"16.0")) %init(Recents15);
}
