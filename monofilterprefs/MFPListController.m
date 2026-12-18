#import <Preferences/PSListController.h>

@interface MFPListController : PSListController
@end

@implementation MFPListController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self loadSpecifiersFromPlistName:@"Root" target:self];
    }
    return _specifiers;
}

@end
