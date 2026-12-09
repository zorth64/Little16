#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>
#include <spawn.h>
#include <sys/wait.h>

@interface PSListController (Method)
-(BOOL)containsSpecifier:(id)arg1;
@end

@interface L16RootListController : PSListController
@property (nonatomic, retain) UIBarButtonItem *respringButton;
@property (nonatomic, retain) UILabel *titleLabel;
@property (nonatomic, retain) UIImageView *iconView;
@property (nonatomic, retain) UIView *headerView;

@property(nonatomic, retain) NSString *tintColor;
 
@end

@interface UIImage (Private)
+ (UIImage*)kitImageNamed:(NSString*)name;
@end

@interface UIColor (libappearancecell)
+ (UIColor *)colorFromHexString:(NSString *)hexString;
@end

@interface L16AppearanceSelectionTableCell : PSTableCell
@property(nonatomic, retain) UIStackView *containerStackView;
@property(nonatomic, retain) NSArray *options;

- (void)updateForType:(int)type;
@end

@interface L16AppearanceTypeStackView : UIStackView
@property(nonatomic, retain) L16AppearanceSelectionTableCell *hostController;

@property(nonatomic, retain) UIImageView *iconView;
@property(nonatomic, retain) UILabel *captionLabel;
@property(nonatomic, retain) UIButton *checkmarkButton;

@property(nonatomic, retain) UIImpactFeedbackGenerator *feedbackGenerator;
@property(nonatomic, retain) UILongPressGestureRecognizer *tapGestureRecognizer;

@property(nonatomic, assign) int type;
@property(nonatomic, retain) NSString *defaultsIdentifier;
@property(nonatomic, retain) NSString *postNotification;
@property(nonatomic, retain) NSString *key;
@property(nonatomic, retain) NSString *tintColor;

- (L16AppearanceTypeStackView *)initWithType:(int)type forController:(L16AppearanceSelectionTableCell *)controller withImage:(UIImage *)image andText:(NSString *)text andSpecifier:(PSSpecifier *)specifier;
- (void)buttonTapped:(UILongPressGestureRecognizer *)sender;
@end

@interface L16PSButtonCell : PSTableCell
@end
