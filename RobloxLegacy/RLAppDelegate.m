#import "RLAppDelegate.h"

@implementation RLAppDelegate
@synthesize window = _window;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    self.window = [[[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]] autorelease];
    UIViewController *controller = [[[UIViewController alloc] init] autorelease];
    controller.view.backgroundColor = [UIColor colorWithRed:0.94 green:0.94 blue:0.96 alpha:1.0];

    UINavigationBar *bar = [[[UINavigationBar alloc] initWithFrame:CGRectMake(0, 0, 320, 44)] autorelease];
    UINavigationItem *item = [[[UINavigationItem alloc] initWithTitle:@"Roblox Legacy"] autorelease];
    [bar pushNavigationItem:item animated:NO];
    [controller.view addSubview:bar];

    UILabel *message = [[[UILabel alloc] initWithFrame:CGRectMake(18, 72, 284, 100)] autorelease];
    message.numberOfLines = 0;
    message.textAlignment = UITextAlignmentCenter;
    message.font = [UIFont systemFontOfSize:15.0];
    message.textColor = [UIColor darkGrayColor];
    message.text = @"Real Roblox service compatibility research\n\nNetwork features are not implemented yet.";
    [controller.view addSubview:message];

    UILabel *target = [[[UILabel alloc] initWithFrame:CGRectMake(12, 185, 296, 30)] autorelease];
    target.textAlignment = UITextAlignmentCenter;
    target.font = [UIFont systemFontOfSize:12.0];
    target.textColor = [UIColor grayColor];
    target.text = @"iPhone 5  |  iOS 6.1.4  |  ARMv7";
    [controller.view addSubview:target];

    self.window.rootViewController = controller;
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)dealloc
{
    [_window release];
    [super dealloc];
}
@end
