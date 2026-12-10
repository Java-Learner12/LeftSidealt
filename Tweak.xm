
#import <UIKit/UIKit.h>
#import <Foundation/Foundation.h>
#import <unistd.h>
#import <math.h>

#pragma mark - Configuration

static const CGFloat kLeftSideWidthRatio = 0.55;

static NSString * const kLeftSideEnabledPath =
    @"/var/mobile/Library/Preferences/com.leftside.enabled";

#pragma mark - State

static BOOL LSIsEnabled(void) {
    return access(kLeftSideEnabledPath.fileSystemRepresentation, F_OK) == 0;
}

static BOOL LSIsExcludedProcess(void) {
    NSString *processName =
        NSProcessInfo.processInfo.processName.lowercaseString;

    static NSSet<NSString *> *excludedProcesses;
    static dispatch_once_t onceToken;

    dispatch_once(&onceToken, ^{
        excludedProcesses = [NSSet setWithArray:@[
            @"springboard",
            @"backboardd",
            @"mediaserverd",
            @"frontboard",
            @"runningboardd",
            @"sharingd",
            @"dasd"
        ]];
    });

    return [excludedProcesses containsObject:processName];
}

#pragma mark - Frame Adjustment

static CGRect LSAdjustedFrame(CGRect frame) {

    if (!LSIsEnabled()) {
        return frame;
    }

    if (LSIsExcludedProcess()) {
        return frame;
    }

    if (!isfinite(frame.origin.x) ||
        !isfinite(frame.origin.y) ||
        !isfinite(frame.size.width) ||
        !isfinite(frame.size.height)) {
        return frame;
    }

    if (CGRectIsNull(frame) || CGRectIsInfinite(frame)) {
        return frame;
    }

    UIScreen *screen = UIScreen.mainScreen;

    if (screen == nil) {
        return frame;
    }

    CGFloat screenWidth = CGRectGetWidth(screen.bounds);

    if (!isfinite(screenWidth) || screenWidth <= 0.0) {
        return frame;
    }

    CGFloat targetWidth =
        floor(screenWidth * kLeftSideWidthRatio);

    if (targetWidth <= 0.0) {
        return frame;
    }

    if (CGRectGetWidth(frame) > targetWidth) {
        frame.origin.x = 0.0;
        frame.size.width = targetWidth;
    }

    return frame;
}

#pragma mark - UIWindow Hook

%hook UIWindow

- (void)setFrame:(CGRect)frame {

    CGRect adjustedFrame = LSAdjustedFrame(frame);

    %orig(adjustedFrame);
}

%end
