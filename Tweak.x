#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <math.h>

static NSString *const kPrefsPath = @"/var/mobile/Library/Preferences/com.epic994.monofilter.plist";
static BOOL isEnabled = YES;
static float intensity = 1.0f;
static char kMonoFilterKey;
static Class kCAFilterClass = nil;
static Class kCAEAGLLayerClass = nil;

@interface CAFilter : NSObject
+ (instancetype)filterWithType:(NSString *)type;
@end

@interface CALayer (Private)
@property (nonatomic, strong) NSArray *filters;
@end

static void loadPrefs() {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    id enabledObj = prefs ? [prefs objectForKey:@"isEnabled"] : nil;
    id intensityObj = prefs ? [prefs objectForKey:@"intensity"] : nil;

    isEnabled = enabledObj ? [enabledObj boolValue] : YES;
    intensity = intensityObj ? [intensityObj floatValue] : 1.0f;
}

static BOOL shouldSkipWindow(UIWindow *window) {
    if (!window) return YES;

    NSString *cls = NSStringFromClass([window class]);
    if ([cls isEqualToString:@"UIStatusBarWindow"] ||
        [cls isEqualToString:@"UITextEffectsWindow"] ||
        [cls isEqualToString:@"UIRemoteKeyboardWindow"]) {
        return YES;
    }

    // Avoid breaking zero-copy direct scanout for full-screen OpenGL games
    if (kCAEAGLLayerClass && window.rootViewController &&
        [window.rootViewController.view.layer isKindOfClass:kCAEAGLLayerClass]) {
        return YES;
    }

    return NO;
}

static void stripWindowFilter(UIWindow *window) {
    if (!window) return;
    id cachedFilter = objc_getAssociatedObject(window, &kMonoFilterKey);
    if (!cachedFilter) return;

    CALayer *layer = window.layer;
    NSArray *currentFilters = layer.filters;
    if (!currentFilters) return;

    NSUInteger idx = [currentFilters indexOfObjectIdenticalTo:cachedFilter];
    if (idx != NSNotFound) {
        if (currentFilters.count == 1) {
            layer.filters = nil;
        } else {
            NSMutableArray *mutable = [currentFilters mutableCopy];
            [mutable removeObjectAtIndex:idx];
            layer.filters = mutable;
        }
    }
}

static void updateWindowFilter(UIWindow *window, BOOL forceUpdate) {
    if (shouldSkipWindow(window)) return;

    if (window.hidden || !isEnabled || intensity <= 0.0f) {
        stripWindowFilter(window);
        return;
    }

    CALayer *layer = window.layer;
    NSArray *currentFilters = layer.filters;
    id cachedFilter = objc_getAssociatedObject(window, &kMonoFilterKey);
    BOOL isAttached = (cachedFilter && currentFilters && [currentFilters indexOfObjectIdenticalTo:cachedFilter] != NSNotFound);

    if (!forceUpdate && isAttached) return;

    float saturation = 1.0f - intensity;

    if (!cachedFilter) {
        cachedFilter = [kCAFilterClass filterWithType:@"colorSaturate"];
        if (!cachedFilter) return;
        [cachedFilter setValue:[NSNumber numberWithFloat:saturation] forKey:@"inputAmount"];
        objc_setAssociatedObject(window, &kMonoFilterKey, cachedFilter, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    } else if (forceUpdate) {
        [cachedFilter setValue:[NSNumber numberWithFloat:saturation] forKey:@"inputAmount"];
    }

    if (isAttached) {
        // Re-assign array to notify CoreAnimation of the updated inputAmount
        layer.filters = currentFilters;
    } else {
        NSMutableArray *mutable = currentFilters ? [currentFilters mutableCopy] : [NSMutableArray arrayWithCapacity:1];
        [mutable addObject:cachedFilter];
        layer.filters = mutable;
    }
}

static void applyToAllWindows(BOOL forceUpdate) {
    for (UIWindow *window in [[UIApplication sharedApplication] windows]) {
        updateWindowFilter(window, forceUpdate);
    }
}

static void prefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    loadPrefs();
    dispatch_async(dispatch_get_main_queue(), ^{
        applyToAllWindows(YES);
    });
}

%hook UIWindow

- (void)makeKeyAndVisible {
    %orig;
    updateWindowFilter(self, NO);
}

- (void)setHidden:(BOOL)hidden {
    %orig;
    if (hidden) {
        stripWindowFilter(self);
    } else {
        updateWindowFilter(self, NO);
    }
}

%end

%ctor {
    // Skip non-bundle helper processes
    if (![[NSBundle mainBundle] bundleIdentifier]) return;

    kCAFilterClass = NSClassFromString(@"CAFilter");
    if (!kCAFilterClass) return;
    kCAEAGLLayerClass = NSClassFromString(@"CAEAGLLayer");

    loadPrefs();

    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        prefsChanged,
        CFSTR("com.epic994.monofilter/prefsChanged"),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );

    [[NSNotificationCenter defaultCenter] addObserverForName:UIWindowDidBecomeVisibleNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        UIWindow *win = (UIWindow *)[note object];
        if ([win isKindOfClass:[UIWindow class]]) {
            updateWindowFilter(win, NO);
        }
    }];
}
