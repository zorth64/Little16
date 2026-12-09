#import <UIKit/UIKit.h>
#import <CoreFoundation/CoreFoundation.h>

#define OffsetValue(value, offset) (value + offset)
#define CGRectSetY(rect, y) CGRectMake(rect.origin.x, y, rect.size.width, rect.size.height)
#define CGRectOffsetY(rect, y) CGRectMake(rect.origin.x, rect.origin.x + y, rect.size.width, rect.size.height)

static CFStringRef const kLittle16PreferencesDomain = CFSTR("com.zorth64.little16");
static CFStringRef const kLittle16PreferencesChangedNotification = CFSTR("com.zorth64.little16/preferences.changed");

static BOOL enabled = YES;
static BOOL homeGesturesEnabled = YES;
static BOOL lockScreenLayoutEnabled = YES;
static BOOL quickActionsEnabled = YES;
static BOOL hideBackNavigationEnabled = YES;
static BOOL fakeIslandEnabled = YES;
static BOOL roundedCornersEnabled = YES;
static CGFloat roundedCornerRadius = 30.0;
static BOOL modernStatusBarEnabled = YES;
static BOOL homeScreenLayoutEnabled = YES;
static BOOL reachabilityEnabled = YES;
static CGFloat reachabilitySwipeHeight = 80.0;
static BOOL iPadSwitcherEnabled = YES;
static BOOL floatingDockEnabled = YES;
static BOOL controlCenterEnabled = YES;

static BOOL Little16BoolPreference(CFStringRef key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    BOOL result = [(__bridge id)value boolValue];
    CFRelease(value);
    return result;
}

static CGFloat Little16CGFloatPreference(CFStringRef key, CGFloat fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    CGFloat result = [(__bridge id)value doubleValue];
    CFRelease(value);
    return result;
}

static void Little16ReloadPreferences(void) {
    enabled = Little16BoolPreference(CFSTR("enabled"), YES);
    homeGesturesEnabled = Little16BoolPreference(CFSTR("homeGesturesEnabled"), YES);
    lockScreenLayoutEnabled = Little16BoolPreference(CFSTR("lockScreenLayoutEnabled"), YES);
    quickActionsEnabled = Little16BoolPreference(CFSTR("quickActionsEnabled"), YES);
    hideBackNavigationEnabled = Little16BoolPreference(CFSTR("hideBackNavigationEnabled"), YES);
    fakeIslandEnabled = Little16BoolPreference(CFSTR("fakeIslandEnabled"), YES);
    roundedCornersEnabled = Little16BoolPreference(CFSTR("roundedCornersEnabled"), YES);
    roundedCornerRadius = Little16CGFloatPreference(CFSTR("roundedCornerRadius"), 30.0);
    modernStatusBarEnabled = Little16BoolPreference(CFSTR("modernStatusBarEnabled"), YES);
    homeScreenLayoutEnabled = Little16BoolPreference(CFSTR("homeScreenLayoutEnabled"), YES);
    reachabilityEnabled = Little16BoolPreference(CFSTR("reachabilityEnabled"), YES);
    reachabilitySwipeHeight = Little16CGFloatPreference(CFSTR("reachabilitySwipeHeight"), 80.0);
    iPadSwitcherEnabled = Little16BoolPreference(CFSTR("iPadSwitcherEnabled"), YES);
    floatingDockEnabled = Little16BoolPreference(CFSTR("floatingDockEnabled"), YES);
    controlCenterEnabled = Little16BoolPreference(CFSTR("controlCenterEnabled"), YES);
}

static void Little16PreferencesChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    Little16ReloadPreferences();
}

%hook SBHomeGestureSettings
- (bool)isHomeGestureEnabled {
    return enabled && homeGesturesEnabled ? YES : %orig;
}
%end

%hook BSPlatform
- (NSInteger)homeButtonType {
	return enabled && homeGesturesEnabled ? 2 : %orig;
}
%end

@interface CSProminentDisplayViewController : UIViewController
-(UIColor *)textColor;
@end

%hook CSProminentLayoutController
- (double)subtitleElementBoundingTopY {
	return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, -34) : %orig;
}
- (double)timeElementBoundingTopY {
	return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, -12) : %orig;
}
- (double)complicationElementBoundingTopY {
	return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, 86) : %orig;
}
+(double)leadingPortraitLayoutInset {
    return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, 26) : %orig;
}
%end

%hook CSGraphicComplicationLayoutProvider
+(double)complicationEdgeInset {
	return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, 6) : %orig;
}
+(double)interComplicationSpacingExcludingInnerInset {
	return enabled && lockScreenLayoutEnabled ? OffsetValue(%orig, 17) : %orig;
}
%end

@interface UIScreen (Private)
@property (atomic, assign, readonly) NSUInteger screenSizeCategory;
@end

%hook SBHDefaultIconListLayoutProvider
-(NSUInteger)screenType {
    return enabled && homeGesturesEnabled ? UIScreen.mainScreen.screenSizeCategory - 1 : %orig;
}
%end

%hook CSQuickActionsViewController
+ (BOOL)deviceSupportsButtons {
 	return enabled && quickActionsEnabled ? YES : %orig;
}
%end

@interface CSQuickActionsView : UIView
- (UIEdgeInsets)_buttonOutsets;
@property (nonatomic, retain) UIControl *flashlightButton; 
@property (nonatomic, retain) UIControl *cameraButton;
@end

%hook CSQuickActionsView
- (BOOL)_prototypingAllowsButtons {
    return enabled && quickActionsEnabled ? YES : %orig;
}
- (void)_layoutQuickActionButtons {
    if (!(enabled && quickActionsEnabled)) {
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
    if (enabled && hideBackNavigationEnabled) {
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
    if (enabled && roundedCornersEnabled) {
        self.clipsToBounds = YES;
        self._continuousCornerRadius = roundedCornerRadius;
    }

	static IslandContainerView *container = nil;

    if (!(enabled && fakeIslandEnabled)) {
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

	if (!(enabled && fakeIslandEnabled) || !island) {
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

    if (!(enabled && fakeIslandEnabled)) {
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
    return enabled && roundedCornersEnabled ? roundedCornerRadius : %orig;
}
%end

%hook SBFluidSwitcherViewController
- (double)displayCornerRadius {
	return enabled && roundedCornersEnabled ? roundedCornerRadius : %orig;
}
%end

%hook _UIStatusBarVisualProvider_iOS
+ (Class)class {
    return enabled && modernStatusBarEnabled ? %c(_UIStatusBarVisualProvider_Split828) : %orig;
}
%end

%hook _UIStatusBarVisualProvider_FixedSplit
+(double)height {
	return enabled && modernStatusBarEnabled ? 20 : %orig;
}
+(CGSize)notchSize {
	CGSize size = %orig;
	if (!(enabled && modernStatusBarEnabled)) {
		return size;
	}
	size.width -= 30;
	size.height -= 10;
	return size;
}
-(NSDirectionalEdgeInsets)leadingEdgeInsets {
    NSDirectionalEdgeInsets insets = %orig;
	if (!(enabled && modernStatusBarEnabled)) {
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
	if (!(enabled && modernStatusBarEnabled)) {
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
	return enabled && modernStatusBarEnabled ? %orig + 26.0 : %orig;
}
+(double)pillCenteringOffset {
	return enabled && modernStatusBarEnabled ? %orig - 20.0 : %orig;
}
%end

%hook SBIconListGridLayoutConfiguration
- (UIEdgeInsets)portraitLayoutInsets { 
    UIEdgeInsets const x = %orig;
	if (!(enabled && homeScreenLayoutEnabled)) {
		return x;
	}
	NSUInteger const countRows = MSHookIvar<NSUInteger>(self, "_numberOfPortraitRows");
    if (countRows < 4) {
        return x;
    }
    return UIEdgeInsetsMake(x.top+19, x.left, x.bottom-10, x.right);
    // return UIEdgeInsetsMake(x.top+10, x.left, x.bottom-8, x.right);
}
%end

%hook SBTodayViewController
-(UIEdgeInsets)_effectiveLayoutInsets {
	UIEdgeInsets insets = %orig;
	if (!(enabled && homeScreenLayoutEnabled)) {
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
    %orig(enabled && reachabilityEnabled ? reachabilitySwipeHeight : systemWideSwipeDownHeight);
}
%end

%hook SBAppSwitcherSettings
-(void)setSwitcherStyle:(NSInteger)arg1 {
    return %orig(enabled && iPadSwitcherEnabled ? 2 : arg1);
}
%end

%hook SBFloatingDockController
+ (BOOL)isFloatingDockSupported {
	return enabled && floatingDockEnabled ? YES : %orig;
}
%end

%hook CSCombinedListViewController
- (UIEdgeInsets)_listViewDefaultContentInsets {
    UIEdgeInsets orig = %orig;
	if (!(enabled && controlCenterEnabled)) {
		return orig;
	}

    orig.top -= 20;
    return orig;
}
%end

%hook CCUIHeaderPocketView
- (void)setFrame:(CGRect)frame {
    %orig(enabled && controlCenterEnabled ? CGRectSetY(frame, frame.origin.y) : frame);
}
- (void)setCompactScaleTransform:(CGAffineTransform)arg1 {
    %orig;
}
%end

%hook CCSControlCenterDefaults
- (unsigned long long)_defaultPresentationGesture {
    return enabled && controlCenterEnabled ? 1 : %orig;
}
%end

%hook SBControlCenterController
- (unsigned long long)presentingEdge {
    return enabled && controlCenterEnabled ? 1 : %orig;
}
%end

%ctor {
    Little16ReloadPreferences();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, Little16PreferencesChanged, kLittle16PreferencesChangedNotification, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}
