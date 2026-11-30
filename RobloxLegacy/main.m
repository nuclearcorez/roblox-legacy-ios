#import <UIKit/UIKit.h>
#import "RLAppDelegate.h"

int main(int argc, char *argv[])
{
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    int result = UIApplicationMain(argc, argv, nil, NSStringFromClass([RLAppDelegate class]));
    [pool release];
    return result;
}
