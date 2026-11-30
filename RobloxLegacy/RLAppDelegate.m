#import "RLAppDelegate.h"

@interface RLHomeViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate> {
    UITableView *_tableView;
    UISearchBar *_searchBar;
    NSArray *_allRows;
    NSArray *_visibleRows;
    NSString *_screenTitle;
    BOOL _showDiagnostics;
}
- (id)initWithTitle:(NSString *)title diagnostics:(BOOL)diagnostics;
@end

@implementation RLHomeViewController

- (id)initWithTitle:(NSString *)title diagnostics:(BOOL)diagnostics
{
    self = [super init];
    if (self) {
        _screenTitle = [title copy];
        _showDiagnostics = diagnostics;
        if (diagnostics) {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Device: iPhone 5 / ARMv7",
                @"Target OS: iOS 6.1.4",
                @"Client UI: local prototype",
                @"Service adapter: not connected",
                @"Game engine: not integrated",
                @"Session status: not connected", nil];
        } else if ([title isEqualToString:@"Favorites"]) {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Your favorites will appear here",
                @"Sign-in and account sync are not implemented", nil];
        } else {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Discover",
                @"Popular experiences",
                @"Recently played",
                @"Featured experiences",
                @"Search Roblox experiences", nil];
        }
        _visibleRows = [_allRows retain];
    }
    return self;
}

- (void)loadView
{
    UIView *root = [[[UIView alloc] initWithFrame:[[UIScreen mainScreen] applicationFrame]] autorelease];
    root.backgroundColor = [UIColor colorWithRed:0.91 green:0.92 blue:0.94 alpha:1.0];

    if (!_showDiagnostics) {
        _searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, root.bounds.size.width, 44)];
        _searchBar.delegate = self;
        _searchBar.placeholder = @"Search experiences";
        _searchBar.autocorrectionType = UITextAutocorrectionTypeNo;
        [root addSubview:_searchBar];
    }

    CGFloat top = _showDiagnostics ? 0 : 44;
    _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, top, root.bounds.size.width,
                         root.bounds.size.height - top) style:UITableViewStyleGrouped];
    _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tableView.dataSource = self;
    _tableView.delegate = self;
    [root addSubview:_tableView];
    self.view = root;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [_visibleRows count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *CellIdentifier = @"LegacyRow";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (!cell)
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle
                                      reuseIdentifier:CellIdentifier] autorelease];

    NSString *value = [_visibleRows objectAtIndex:indexPath.row];
    cell.textLabel.text = value;
    cell.textLabel.font = [UIFont boldSystemFontOfSize:15.0];
    cell.detailTextLabel.text = _showDiagnostics ? @"Current build information" : @"Service connection not configured";
    cell.detailTextLabel.textColor = [UIColor grayColor];
    cell.selectionStyle = _showDiagnostics ? UITableViewCellSelectionStyleNone : UITableViewCellSelectionStyleBlue;
    if (!_showDiagnostics && indexPath.row > 0)
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    else
        cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText
{
    if ([searchText length] == 0) {
        [_visibleRows release];
        _visibleRows = [_allRows retain];
    } else {
        NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF CONTAINS[cd] %@", searchText];
        NSArray *matches = [_allRows filteredArrayUsingPredicate:predicate];
        [_visibleRows release];
        _visibleRows = [matches retain];
    }
    [_tableView reloadData];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (_showDiagnostics)
        return;

    UIAlertView *alert = [[[UIAlertView alloc] initWithTitle:@"Not connected"
        message:@"The legacy interface is in place, but the modern service adapter and game engine are not implemented yet."
        delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil] autorelease];
    [alert show];
}

- (void)dealloc
{
    [_tableView release];
    [_searchBar release];
    [_allRows release];
    [_visibleRows release];
    [_screenTitle release];
    [super dealloc];
}
@end

@implementation RLAppDelegate
@synthesize window = _window;

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    self.window = [[[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]] autorelease];

    RLHomeViewController *games = [[[RLHomeViewController alloc] initWithTitle:@"Games" diagnostics:NO] autorelease];
    games.title = @"Roblox";
    UINavigationController *gamesNavigation = [[[UINavigationController alloc] initWithRootViewController:games] autorelease];
    gamesNavigation.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"Games" image:nil tag:0] autorelease];

    RLHomeViewController *favorites = [[[RLHomeViewController alloc] initWithTitle:@"Favorites" diagnostics:NO] autorelease];
    favorites.title = @"Favorites";
    UINavigationController *favoritesNavigation = [[[UINavigationController alloc] initWithRootViewController:favorites] autorelease];
    favoritesNavigation.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"Favorites" image:nil tag:1] autorelease];

    RLHomeViewController *more = [[[RLHomeViewController alloc] initWithTitle:@"Diagnostics" diagnostics:YES] autorelease];
    more.title = @"Diagnostics";
    UINavigationController *moreNavigation = [[[UINavigationController alloc] initWithRootViewController:more] autorelease];
    moreNavigation.tabBarItem = [[[UITabBarItem alloc] initWithTitle:@"More" image:nil tag:2] autorelease];

    UITabBarController *tabs = [[[UITabBarController alloc] init] autorelease];
    tabs.viewControllers = [NSArray arrayWithObjects:gamesNavigation, favoritesNavigation, moreNavigation, nil];
    self.window.rootViewController = tabs;
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)dealloc
{
    [_window release];
    [super dealloc];
}
@end
