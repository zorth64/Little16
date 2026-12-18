#include "L16RootListController.h"
#import <Foundation/Foundation.h>

#include <rootless.h>

#ifdef THEOS_PACKAGE_SCHEME_ROOTHIDE
#include <roothide.h>
#endif

#ifndef kCFCoreFoundationVersionNumber_iOS_16_0
#define kCFCoreFoundationVersionNumber_iOS_16_0 1946.10
#endif
#define kSLSystemVersioniOS16 kCFCoreFoundationVersionNumber >= kCFCoreFoundationVersionNumber_iOS_16_0

static CFStringRef const kLittle16PreferencesDomain = CFSTR("com.zorth64.little16");
static CFStringRef const kLittle16PreferencesChangedNotification = CFSTR("com.zorth64.little16/preferences.changed");

static BOOL ReadBoolPreference(NSString *key, BOOL fallback) {
    CFPropertyListRef value = CFPreferencesCopyAppValue((__bridge CFStringRef)key, kLittle16PreferencesDomain);
    if (!value) {
        return fallback;
    }

    BOOL result = [(__bridge id)value boolValue];
    CFRelease(value);
    return result;
}

#define ButtonColor [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) { \
    if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) { \
        return [UIColor colorWithRed:60/255.0f green:170/255.0f blue:1.0f alpha:1.0f]; \
    } else { \
        return [UIColor colorWithRed:30/255.0f green:130/255.0f blue:220/255.0f alpha:1.0f]; \
    } \
}]

#define AccentColor [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) { \
    if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) { \
        return [UIColor colorWithRed:60/255.0f green:170/255.0f blue:1.0f alpha:1.0f]; \
    } else { \
        return [UIColor colorWithRed:0.0f green:142/255.0f blue:240/255.0f alpha:1.0f]; \
    } \
}]

@interface L16RootListController ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, PSSpecifier *> *savedSpecifiers;
@end

@implementation L16RootListController

@synthesize respringButton;

- (instancetype)init {
    self = [super init];

    if (self) {
		
		#ifdef THEOS_PACKAGE_SCHEME_ROOTHIDE
		NSBundle *bundle = [NSBundle bundleWithPath:jbroot(ROOT_PATH_NS(@"/Library/PreferenceBundles/Little16.bundle"))];
		#else
		NSBundle *bundle = [NSBundle bundleWithPath:ROOT_PATH_NS(@"/Library/PreferenceBundles/Little16.bundle")];
		#endif
		
        self.respringButton = [[UIBarButtonItem alloc] initWithTitle:@"Respring"
                                    style:UIBarButtonItemStylePlain
                                    target:self
                                    action:@selector(respring:)];
        self.navigationItem.rightBarButtonItem = self.respringButton;
        self.navigationItem.titleView = [UIView new];
        self.titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0,0,10,10)];
        self.titleLabel.font = [UIFont boldSystemFontOfSize:17];
        self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        self.titleLabel.text = @"Little16";
        [self.navigationItem.titleView addSubview:self.titleLabel];
    
        self.iconView = [[UIImageView alloc] initWithFrame:CGRectMake(0,0,10,10)];
        self.iconView.contentMode = UIViewContentModeScaleAspectFit;
		NSString *iconPath = [bundle pathForResource:@"icon@3x" ofType:@"png"];
        self.iconView.image = [UIImage imageWithContentsOfFile:iconPath];
        self.iconView.translatesAutoresizingMaskIntoConstraints = NO;
        self.iconView.alpha = 0.0;
        [self.navigationItem.titleView addSubview:self.iconView];

        self.headerView = [[UIView alloc] initWithFrame:CGRectMake(0,0,200,200)];
        UIImageView *headerImageView = [[UIImageView alloc] initWithFrame:CGRectMake(0,0,200,200)];
        headerImageView.contentMode = UIViewContentModeScaleAspectFill;
		NSString *imagePath = [bundle pathForResource:@"Banner" ofType:@"png"];
        headerImageView.image = [UIImage imageWithContentsOfFile:imagePath];
        headerImageView.translatesAutoresizingMaskIntoConstraints = NO;
        [self.headerView addSubview:headerImageView];
    
        [NSLayoutConstraint activateConstraints:@[
            [self.titleLabel.topAnchor constraintEqualToAnchor:self.navigationItem.titleView.topAnchor],
            [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.navigationItem.titleView.leadingAnchor],
            [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.navigationItem.titleView.trailingAnchor],
            [self.titleLabel.bottomAnchor constraintEqualToAnchor:self.navigationItem.titleView.bottomAnchor],
            [self.iconView.topAnchor constraintEqualToAnchor:self.navigationItem.titleView.topAnchor],
            [self.iconView.leadingAnchor constraintEqualToAnchor:self.navigationItem.titleView.leadingAnchor],
            [self.iconView.trailingAnchor constraintEqualToAnchor:self.navigationItem.titleView.trailingAnchor],
            [self.iconView.bottomAnchor constraintEqualToAnchor:self.navigationItem.titleView.bottomAnchor],
            [headerImageView.topAnchor constraintEqualToAnchor:self.headerView.topAnchor],
            [headerImageView.leadingAnchor constraintEqualToAnchor:self.headerView.leadingAnchor],
            [headerImageView.trailingAnchor constraintEqualToAnchor:self.headerView.trailingAnchor],
            [headerImageView.bottomAnchor constraintEqualToAnchor:self.headerView.bottomAnchor],
        ]];
    }

    return self;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat const offsetY = scrollView.contentOffset.y;

    if (offsetY > 60) {
        [UIView animateWithDuration:0.2 animations:^{
            self.iconView.alpha = 1.0;
            self.titleLabel.alpha = 0.0;
        }];
    } else {
        [UIView animateWithDuration:0.2 animations:^{
            self.iconView.alpha = 0.0;
            self.titleLabel.alpha = 1.0;
        }];
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    tableView.tableHeaderView = self.headerView;
    return [super tableView:tableView cellForRowAtIndexPath:indexPath];
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [[self loadSpecifiersFromPlistName:@"Root" target:self] mutableCopy];
        self.savedSpecifiers = [NSMutableDictionary dictionary];

        for (PSSpecifier *specifier in _specifiers) {
            NSString *identifier = specifier.properties[@"id"];
            if (identifier) {
                self.savedSpecifiers[identifier] = specifier;
            }
        }
    }

    return _specifiers;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
	
    [[UISwitch appearanceWhenContainedInInstancesOfClasses:@[self.class]] setOnTintColor:AccentColor];
    [[UISlider appearanceWhenContainedInInstancesOfClasses:@[self.class]] setTintColor:AccentColor];
	
	UIColor *navBarColor = [UIColor colorWithDynamicProvider:^UIColor * _Nonnull(UITraitCollection * _Nonnull traitCollection) {
	    if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
	        return [UIColor colorWithRed:0.0f green:143/255.0f blue:1.0f alpha:1.0f];
	    } else {
	        return [UIColor colorWithRed:80/255.0f green:170/255.0f blue:1.0f alpha:1.0f];
	    }
	}];
	
	self.navigationController.navigationController.navigationBar.tintColor = navBarColor;
	
	[self resetSpecifiers];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
	
    self.navigationController.navigationController.navigationBar.tintColor = nil;
}

- (void)viewDidLoad {
    [super viewDidLoad];
}

-(void)reloadSpecifiers {
    [super reloadSpecifiers];
	
	[self resetSpecifiers];
}

- (void)updateDependentSpecifiersAnimated:(BOOL)animated {
    [self specifiers];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    [super setPreferenceValue:value specifier:specifier];
    CFPreferencesAppSynchronize(kLittle16PreferencesDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), kLittle16PreferencesChangedNotification, NULL, NULL, YES);

    NSString *key = specifier.properties[@"key"];
	
    // if ([key isEqualToString:@"roundedCornersEnabled"] || [key isEqualToString:@"reachabilityEnabled"] || [key isEqualToString:@"floatingDockRecents"]) {
    //     [self updateDependentSpecifiersAnimated:YES];
    // }
	
	if ([key isEqualToString:@"modernGesturesEnabled"]) {
		[self reloadSpecifierID:@"modernStatusBarEnabled" animated:YES];
		[self reloadSpecifierID:@"homeGesturesEnabled" animated:YES];
		
		if ([value boolValue]) {
			BOOL hasSpecID = [self containsSpecifier:self.savedSpecifiers[@"showDockInApps"]];
			if (![self containsSpecifier:self.savedSpecifiers[@"reachabilityEnabled"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilityEnabled"]]
	                       afterSpecifierID:hasSpecID ? @"showDockInApps" : @"controlCenterGesture" animated:YES];
			}
			
			if (ReadBoolPreference(@"reachabilityEnabled", NO)) {
				if (![self containsSpecifier:self.savedSpecifiers[@"reachabilitySwipeHeight"]]) {
					[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]]
		                       afterSpecifierID:@"reachabilityEnabled" animated:YES];
				}
			}
			
			hasSpecID = [self containsSpecifier:self.savedSpecifiers[@"fakeIslandEnabled"]];
			if (![self containsSpecifier:self.savedSpecifiers[@"fixHomeScreenLayout"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"fixHomeScreenLayout"]]
	                       afterSpecifierID:hasSpecID ? @"fakeIslandEnabled" : @"modernStatusBarEnabled" animated:YES];
			}
			if (![self containsSpecifier:self.savedSpecifiers[@"fixLockScreenLayout"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"fixLockScreenLayout"]]
	                       afterSpecifierID:@"fixHomeScreenLayout" animated:YES];
			}
			if (kSLSystemVersioniOS16 && ![self containsSpecifier:self.savedSpecifiers[@"hideBatteryPercentage"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"hideBatteryPercentage"]]
	                       afterSpecifierID:@"fixLockScreenLayout" animated:YES];
			}
			if (![self containsSpecifier:self.savedSpecifiers[@"fakeIslandEnabled"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"fakeIslandEnabled"]]
	                       afterSpecifierID:@"modernStatusBarEnabled" animated:YES];
			}
		} else {
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilityEnabled"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]] animated:YES];
			if (kSLSystemVersioniOS16)
				[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"hideBatteryPercentage"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fixLockScreenLayout"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fixHomeScreenLayout"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fakeIslandEnabled"]] animated:YES];
		}
	}
	
	if ([key isEqualToString:@"roundedCornersEnabled"]) {
		if ([value boolValue]) {
			if (![self containsSpecifier:self.savedSpecifiers[@"cornerRadiusSlider"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"cornerRadiusSlider"]]
	                       afterSpecifierID:@"roundedCornersEnabled" animated:YES];
			}
		} else {
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"cornerRadiusSlider"]] animated:YES];
		}
	}
	
	if ([key isEqualToString:@"reachabilityEnabled"]) {
		if ([value boolValue]) {
			if (![self containsSpecifier:self.savedSpecifiers[@"reachabilitySwipeHeight"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]]
	                       afterSpecifierID:@"reachabilityEnabled" animated:YES];
			}
		} else {
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]] animated:YES];
		}
	}
	
	if ([key isEqualToString:@"floatingDockEnabled"]) {
		if ([value boolValue]) {
			if (![self containsSpecifier:self.savedSpecifiers[@"hideDockSeparator"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"hideDockSeparator"]]
	                       afterSpecifierID:@"hideDockBG" animated:YES];
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockLibrary"]]
	                       afterSpecifierID:@"hideDockSeparator" animated:YES];
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockRecents"]]
	                       afterSpecifierID:@"floatingDockLibrary" animated:YES];
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"showDockOnAppSwitcher"]]
	                       afterSpecifierID:@"floatingDockRecents" animated:YES];
						   
				if (ReadBoolPreference(@"floatingDockRecents", NO)) {
					[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]]
	                       afterSpecifierID:@"floatingDockRecents" animated:YES];
				}
						   
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"showDockInApps"]]
	                       afterSpecifierID:@"controlCenterGesture" animated:YES];
				
			}
		} else {
            [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"hideDockSeparator"]] animated:YES];
            [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockLibrary"]] animated:YES];
            [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockRecents"]] animated:YES];
            [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"showDockOnAppSwitcher"]] animated:YES];
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"showDockInApps"]] animated:YES];
		}
	}
	if ([key isEqualToString:@"floatingDockRecents"]) {
		if ([value boolValue]) {
			if (![self containsSpecifier:self.savedSpecifiers[@"numberOfRecentsOnDock"]]) {
				[self insertContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]]
	                       afterSpecifierID:@"floatingDockRecents" animated:YES];
			}
		} else {
			[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]] animated:YES];
		}
	}
}

- (void)resetSpecifiers {
	if (!ReadBoolPreference(@"roundedCornersEnabled", YES)) {
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"cornerRadiusSlider"]] animated:NO];
    }
	if (!ReadBoolPreference(@"reachabilityEnabled", YES)) {
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]] animated:NO];
    }
	if (!ReadBoolPreference(@"floatingDockRecents", NO)) {
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]] animated:NO];
    }
	if (!ReadBoolPreference(@"modernGesturesEnabled", YES)) {
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilityEnabled"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"reachabilitySwipeHeight"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fixLockScreenLayout"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fixHomeScreenLayout"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"fakeIslandEnabled"]] animated:NO];
    }
	if (!(kSLSystemVersioniOS16 && ReadBoolPreference(@"modernGesturesEnabled", YES)))
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"hideBatteryPercentage"]] animated:NO];
	if (!ReadBoolPreference(@"floatingDockEnabled", YES)) {
        [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"hideDockSeparator"]] animated:NO];
        [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockLibrary"]] animated:NO];
        [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"floatingDockRecents"]] animated:NO];
        [self removeContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"showDockOnAppSwitcher"]] animated:NO];
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"showDockInApps"]] animated:NO];
	} else if (!ReadBoolPreference(@"floatingDockRecents", NO)) {
		[self removeContiguousSpecifiers:@[self.savedSpecifiers[@"numberOfRecentsOnDock"]] animated:NO];
	}
}

- (void)resetPreferences {
    NSArray<NSString *> *keys = @[
        @"enabled", @"modernGesturesEnabled", @"fixLockScreenLayout", @"quickActionsEnabled",
        @"hideBackNavigationEnabled", @"hideBatteryPercentage", @"fakeIslandEnabled",
		@"roundedCornersEnabled", @"cornerRadius", @"fixHomeScreenLayout", @"reachabilityEnabled",
        @"reachabilitySwipeHeight", @"iPadSwitcherEnabled", @"floatingDockEnabled",
		@"floatingDockLibrary",	@"floatingDockRecents",	@"numberOfRecentsOnDock",
		@"numberOfIconsOnDock", @"hideDockBG", @"hideDockSeparator", @"showDockInApps",
		@"showDockOnAppSwitcher", @"controlCenterGesture"
    ];

    for (NSString *key in keys) {
        CFPreferencesSetAppValue((__bridge CFStringRef)key, NULL, kLittle16PreferencesDomain);
    }

    CFPreferencesAppSynchronize(kLittle16PreferencesDomain);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), kLittle16PreferencesChangedNotification, NULL, NULL, YES);
    _specifiers = nil;
    self.savedSpecifiers = nil;
    [self reloadSpecifiers];
}

- (void)respring {
    pid_t pid;
    const char *args[] = {"killall", "SpringBoard", NULL};
    const char *killallPath = [[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/killall"] ? "/usr/bin/killall" : "/var/jb/usr/bin/killall";
    posix_spawn(&pid, killallPath, NULL, NULL, (char * const *)args, NULL);
}

- (void)respring:(id)sender {
    pid_t pid;
    const char *args[] = {"killall", "SpringBoard", NULL};
    const char *killallPath = [[NSFileManager defaultManager] fileExistsAtPath:@"/usr/bin/killall"] ? "/usr/bin/killall" : "/var/jb/usr/bin/killall";
    posix_spawn(&pid, killallPath, NULL, NULL, (char * const *)args, NULL);
}
@end

@implementation L16AppearanceTypeStackView

- (L16AppearanceTypeStackView *)initWithType:(int)type forController:(L16AppearanceSelectionTableCell *)controller withImage:(UIImage *)image andText:(NSString *)text andSpecifier:(PSSpecifier *)specifier {
    self = [super init];
    if (self) {
        self.type = type;
        self.hostController = controller;

        self.key = specifier.properties[@"key"];
        self.postNotification = specifier.properties[@"PostNotification"];
        self.tintColor = specifier.properties[@"tintColor"];

        self.feedbackGenerator = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
        [self.feedbackGenerator prepare];
        
        self.axis = UILayoutConstraintAxisVertical;
        self.alignment = UIStackViewAlignmentCenter;
        self.distribution = UIStackViewDistributionEqualSpacing;
        self.spacing = 8;
        self.translatesAutoresizingMaskIntoConstraints = false;

        self.iconView = [[UIImageView alloc] init];
        self.iconView.clipsToBounds = YES;
        self.iconView.contentMode = UIViewContentModeScaleAspectFit;
        self.iconView.translatesAutoresizingMaskIntoConstraints = false;
        self.iconView.image = image;

        [self addArrangedSubview:self.iconView];
        [self.iconView.widthAnchor constraintEqualToConstant:60].active = true;

        self.captionLabel = [[UILabel alloc] init];
        self.captionLabel.text = text;
        [self.captionLabel setFont:[UIFont systemFontOfSize:17.0f]];
        [self.captionLabel.heightAnchor constraintEqualToConstant:20].active = true;

        [self addArrangedSubview:self.captionLabel];

        [self.captionLabel setTextColor:[UIColor labelColor]];

        self.checkmarkButton = [UIButton buttonWithType:UIButtonTypeCustom];
        self.checkmarkButton.translatesAutoresizingMaskIntoConstraints = false;
		

        CFStringRef key = (__bridge CFStringRef)specifier.properties[@"key"];
		CFPropertyListRef value = CFPreferencesCopyAppValue(key, kLittle16PreferencesDomain);
		
		BOOL currentValue = value
		    ? [(__bridge id)value boolValue]
		    : [specifier.properties[@"default"] boolValue];
		
		if (value) {
		    CFRelease(value);
		}
		
		self.checkmarkButton.selected = currentValue == (self.type == 1);


        self.checkmarkButton.tintColor = (self.checkmarkButton.selected) ? (self.tintColor ? [UIColor colorFromHexString:self.tintColor] : AccentColor) : [UIColor systemGrayColor];
        [self.checkmarkButton.heightAnchor constraintEqualToConstant:22].active = true;
        [self.checkmarkButton.widthAnchor constraintEqualToConstant:22].active = true;

        [self.checkmarkButton setImage:[[UIImage kitImageNamed:@"UIRemoveControlMultiNotCheckedImage.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
        [self.checkmarkButton setImage:[[UIImage kitImageNamed:@"UITintedCircularButtonCheckmark.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateSelected];
        [self.checkmarkButton addTarget:self action:@selector(buttonTapped) forControlEvents:UIControlEventTouchUpInside];
        [self addArrangedSubview:self.checkmarkButton];

        self.tapGestureRecognizer = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(buttonTapped:)];
        self.tapGestureRecognizer.minimumPressDuration = 0;
        [self setUserInteractionEnabled:true];
        [self addGestureRecognizer:self.tapGestureRecognizer];
    }

    return self;
}

- (void)buttonTapped:(UILongPressGestureRecognizer *)sender {
    if(sender.state == UIGestureRecognizerStateBegan) {
        [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            self.alpha = 0.5;
        } completion:^(BOOL finished) {}];
    } else if (sender.state == UIGestureRecognizerStateEnded) {
        [UIView animateWithDuration:0.1 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            self.alpha = 1;
            [self.hostController updateForType:self.type];
        } completion:^(BOOL finished) {}];

        [self.feedbackGenerator impactOccurred];

        CFPreferencesSetAppValue(
		    (__bridge CFStringRef)self.key,
		    self.type == 1 ? kCFBooleanTrue : kCFBooleanFalse,
		    kLittle16PreferencesDomain
		);
		
		CFPreferencesAppSynchronize(kLittle16PreferencesDomain);

        if(self.postNotification) {
            CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)self.postNotification, NULL, NULL, true);
        }
    }
}

@end

@implementation L16AppearanceSelectionTableCell

- (L16AppearanceSelectionTableCell *)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier specifier:specifier];

    if (self) {
        NSBundle *prefsBundle = [NSBundle bundleForClass:[specifier.target class]];
        self.options = specifier.properties[@"options"];

        self.containerStackView = [[UIStackView alloc] init];
        self.containerStackView.axis = UILayoutConstraintAxisHorizontal;
        self.containerStackView.alignment = UIStackViewAlignmentCenter;
        self.containerStackView.distribution = UIStackViewDistributionEqualSpacing;
        self.containerStackView.spacing = 60;
        self.containerStackView.translatesAutoresizingMaskIntoConstraints = false;

        for (NSDictionary *option in self.options) {
            L16AppearanceTypeStackView *stackView = [[L16AppearanceTypeStackView alloc] initWithType:[self.options indexOfObject:option] 
                                                                                  forController:self 
                                                                                  withImage:[UIImage imageNamed:option[@"image"] inBundle:prefsBundle compatibleWithTraitCollection:NULL]
                                                                                  andText:option[@"text"]
                                                                                  andSpecifier:specifier];
            [self.containerStackView addArrangedSubview:stackView];
            [stackView.topAnchor constraintEqualToAnchor:self.containerStackView.topAnchor constant:16].active = true;
            [stackView.bottomAnchor constraintEqualToAnchor:self.containerStackView.bottomAnchor constant:-16].active = true;
        }

        [self.contentView addSubview:self.containerStackView];

        [self.containerStackView.heightAnchor constraintEqualToAnchor:self.heightAnchor].active = true;
        [self.containerStackView.centerXAnchor constraintEqualToAnchor:self.centerXAnchor].active = true;
        [self.containerStackView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor].active = true;
    }

    return self;
}

- (L16AppearanceSelectionTableCell *)initWithSpecifier:(PSSpecifier *)specifier {
    self = [self initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"L16AppearanceSelectionTableCell" specifier:specifier];
    return self;
}

- (void)updateForType:(int)type {
    for (L16AppearanceTypeStackView *subview in self.containerStackView.arrangedSubviews) {
        subview.checkmarkButton.selected = subview.type == type;
        subview.checkmarkButton.tintColor = (subview.checkmarkButton.selected) ? (subview.tintColor ? [UIColor colorFromHexString:subview.tintColor] : AccentColor) : [UIColor systemGrayColor];
    }
}

@end

@implementation L16PSButtonCell

- (void)refreshCellContentsWithSpecifier:(PSSpecifier *)specifier {
    [super refreshCellContentsWithSpecifier:specifier];
    
    self.titleLabel.textColor = ButtonColor;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.titleLabel.textColor = ButtonColor;
}

@end

