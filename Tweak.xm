#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <unistd.h>
#import <math.h>

static const CGFloat kLeftSideWidthRatio = 0.55;
static BOOL LSIsEnabled(void) {
    return access("/var/mobile/Library/Preferences/com.leftside.enabled", F_OK) == 0;
}

/*
 * Prototype scope:
 * - Applies only inside ordinary app processes.
 * - Does NOT modify SpringBoard, lock screen, Control Center or system alerts.
 * - Keeps the window at the left edge and limits its width to 55%.
 *
 * This is a test build, not a complete system-wide solution.
 */
static BOOL LSIsExcludedProcess(void) {
    NSString *name = NSProcessInfo.processInfo.processName.lowercaseString;
    NSArray<NSString *> *excluded = @[
        @"springboard", @"backboardd", @"mediaserverd",
        @" FrontBoard", @"frontboard", @"runningboardd",
        @"sharingd", @" dasd"
    ];
    for (NSString *item in excluded) {
        if ([name isEqualToString:item.stringByTrimmingCharactersInSet(
            NSCharacterSet.whitespaceAndNewlineCharacterSet)]) {
            return YES;
        }
    }
    return NO;
}

static CGRect LSAdjustedFrame(CGRect frame) {
    if (!LSIsEnabled() || LSIsExcludedProcess()) return frame;

    UIScreen *screen = UIScreen.mainScreen;
    CGFloat screenWidth = CGRectGetWidth(screen.bounds);
    if (screenWidth <= 0 || !isfinite(screenWidth)) return frame;

    CGFloat targetWidth = floor(screenWidth * kLeftSideWidthRatio);
    if (CGRectGetWidth(frame) > targetWidth + 1.0) {
        frame.origin.x = 0.0;
        frame.size.width = targetWidth;
    }
    return frame;
}

%hook UIWindow

- (void)setFrame:(CGRect)frame {
    %orig(LSAdjustedFrame(frame));
}

%end
