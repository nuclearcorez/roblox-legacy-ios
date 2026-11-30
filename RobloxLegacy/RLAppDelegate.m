#import "RLAppDelegate.h"
#import "RLRobloxAPI.h"
#import "RLDiscoveryAdapter.h"
#import "RLExperience.h"

@interface RLHomeViewController : UIViewController <UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, UIAlertViewDelegate, RLRobloxAPIRequestDelegate> {
    UITableView *_tableView;
    UISearchBar *_searchBar;
    NSArray *_allRows;
    NSArray *_visibleRows;
    NSArray *_experiences;
    NSString *_screenTitle;
    RLRobloxAPI *_api;
    BOOL _showDiagnostics;
    BOOL _awaitingMetadataAfterSearch;
}
- (id)initWithTitle:(NSString *)title diagnostics:(BOOL)diagnostics;
- (void)loadMetadataForUniverseIDs:(NSArray *)universeIDs;
@end

@implementation RLHomeViewController

- (id)initWithTitle:(NSString *)title diagnostics:(BOOL)diagnostics
{
    self = [super init];
    if (self) {
        _screenTitle = [title copy];
        _showDiagnostics = diagnostics;
        _api = [[RLRobloxAPI alloc] init];
        _api.delegate = self;
        _experiences = [[NSArray alloc] init];

        if (diagnostics) {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Device: iPhone 5 / ARMv7",
                @"Target OS: iOS 6.1.4",
                @"Client UI: local prototype",
                @"Metadata adapter: known-ID lookup only",
                @"Global Discover: not implemented",
                @"Game engine: not integrated",
                @"Session status: not connected", nil];
        } else if ([title isEqualToString:@"Favorites"]) {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Your favorites will appear here",
                @"Sign-in and account sync are not implemented", nil];
        } else {
            _allRows = [[NSArray alloc] initWithObjects:
                @"Search Roblox to find public experiences",
                @"Results come from Roblox public search and metadata APIs", nil];
        }
        _visibleRows = [_allRows retain];
    }
    return self;
}

- (void)loadView
{
    UIView *root = [[[UIView alloc] initWithFrame:[[UIScreen mainScreen] applicationFrame]] autorelease];
    root.backgroundColor = [UIColor colorWithRed:0.055 green:0.12 blue:0.19 alpha:1.0];

    if (!_showDiagnostics) {
        _searchBar = [[UISearchBar alloc] initWithFrame:CGRectMake(0, 0, root.bounds.size.width, 44)];
        _searchBar.delegate = self;
        _searchBar.placeholder = @"Search games";
        _searchBar.tintColor = [UIColor colorWithRed:0.12 green:0.42 blue:0.68 alpha:1.0];
        _searchBar.autocorrectionType = UITextAutocorrectionTypeNo;
        [root addSubview:_searchBar];
    }

    CGFloat top = _showDiagnostics ? 0 : 44;
    _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, top, root.bounds.size.width,
                         root.bounds.size.height - top) style:UITableViewStylePlain];
    _tableView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tableView.backgroundColor = [UIColor colorWithRed:0.055 green:0.12 blue:0.19 alpha:1.0];
    _tableView.separatorColor = [UIColor colorWithRed:0.10 green:0.28 blue:0.42 alpha:1.0];
    _tableView.dataSource = self;
    _tableView.delegate = self;
    [root addSubview:_tableView];
    self.view = root;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationController.navigationBar.tintColor = [UIColor colorWithRed:0.10 green:0.34 blue:0.55 alpha:1.0];
    self.navigationController.navigationBar.translucent = NO;
    UIView *brand = [[[UIView alloc] initWithFrame:CGRectMake(0, 0, 142, 32)] autorelease];
    UIView *mark = [[[UIView alloc] initWithFrame:CGRectMake(1, 5, 22, 22)] autorelease];
    mark.backgroundColor = [UIColor colorWithRed:0.91 green:0.18 blue:0.16 alpha:1.0];
    mark.transform = CGAffineTransformMakeRotation(-0.16);
    UIView *hole = [[[UIView alloc] initWithFrame:CGRectMake(7, 11, 9, 9)] autorelease];
    hole.backgroundColor = [UIColor colorWithRed:0.10 green:0.34 blue:0.55 alpha:1.0];
    hole.transform = CGAffineTransformMakeRotation(-0.16);
    [brand addSubview:mark];
    [brand addSubview:hole];
    UILabel *wordmark = [[[UILabel alloc] initWithFrame:CGRectMake(30, 0, 110, 32)] autorelease];
    wordmark.text = @"ROBLOX";
    wordmark.textColor = [UIColor whiteColor];
    wordmark.backgroundColor = [UIColor clearColor];
    wordmark.font = [UIFont boldSystemFontOfSize:22.0];
    [brand addSubview:wordmark];
    self.navigationItem.titleView = brand;
    if (!_showDiagnostics && [_screenTitle isEqualToString:@"Games"]) {
        self.navigationItem.rightBarButtonItem = [[[UIBarButtonItem alloc]
            initWithTitle:@"Load IDs" style:UIBarButtonItemStylePlain
            target:self action:@selector(promptForUniverseIDs)] autorelease];
    }
}

- (void)promptForUniverseIDs
{
    UIAlertView *alert = [[[UIAlertView alloc] initWithTitle:@"Load experience metadata"
        message:@"Enter one or more numeric universe IDs, separated by commas. This does not search all Roblox experiences."
        delegate:self cancelButtonTitle:@"Cancel" otherButtonTitles:@"Load", nil] autorelease];
    alert.alertViewStyle = UIAlertViewStylePlainTextInput;
    UITextField *field = [alert textFieldAtIndex:0];
    field.placeholder = @"Universe IDs";
    field.keyboardType = UIKeyboardTypeNumbersAndPunctuation;
    [alert show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex != 1)
        return;

    NSString *raw = [[alertView textFieldAtIndex:0] text];
    NSArray *parts = [raw componentsSeparatedByString:@","];
    NSMutableArray *ids = [NSMutableArray array];
    NSEnumerator *enumerator = [parts objectEnumerator];
    NSString *part = nil;
    while ((part = [enumerator nextObject])) {
        NSString *trimmed = [part stringByTrimmingCharactersInSet:
            [NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if ([trimmed length] == 0)
            continue;
        NSScanner *scanner = [NSScanner scannerWithString:trimmed];
        long long value = 0;
        if (![scanner scanLongLong:&value] || ![scanner isAtEnd] || value <= 0) {
            UIAlertView *errorAlert = [[[UIAlertView alloc] initWithTitle:@"Invalid ID"
                message:@"Use positive numeric universe IDs separated by commas."
                delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil] autorelease];
            [errorAlert show];
            return;
        }
        [ids addObject:[NSNumber numberWithLongLong:value]];
        if ([ids count] > 25) {
            UIAlertView *errorAlert = [[[UIAlertView alloc] initWithTitle:@"Too many IDs"
                message:@"Load no more than 25 universe IDs at a time."
                delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil] autorelease];
            [errorAlert show];
            return;
        }
    }
    [self loadMetadataForUniverseIDs:ids];
}

- (void)loadMetadataForUniverseIDs:(NSArray *)universeIDs
{
    NSURL *url = [RLDiscoveryAdapter metadataURLForUniverseIDs:universeIDs];
    if (!url) {
        UIAlertView *alert = [[[UIAlertView alloc] initWithTitle:@"No valid IDs"
            message:@"Enter one or more positive numeric universe IDs."
            delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil] autorelease];
        [alert show];
        return;
    }

    [_api GETPublicJSONAtURL:url];
    self.navigationItem.prompt = @"Loading public metadata…";
}

- (void)robloxAPI:(RLRobloxAPI *)api didLoadJSON:(id)object
{
    if (_awaitingMetadataAfterSearch) {
        _awaitingMetadataAfterSearch = NO;
        NSArray *universeIDs = [RLDiscoveryAdapter universeIDsFromSearchResponse:object];
        if ([universeIDs count] == 0) {
            self.navigationItem.prompt = nil;
            [self showMessage:@"No games found" message:@"Roblox search returned no supported experience results. Try another search term."];
            return;
        }
        NSURL *metadataURL = [RLDiscoveryAdapter metadataURLForUniverseIDs:universeIDs];
        if (!metadataURL) {
            self.navigationItem.prompt = nil;
            [self showMessage:@"Search error" message:@"Could not build the metadata request."];
            return;
        }
        [_api GETPublicJSONAtURL:metadataURL];
        self.navigationItem.prompt = @"Loading game details…";
        return;
    }

    NSError *error = nil;
    NSArray *loaded = [RLDiscoveryAdapter experiencesFromMetadataResponse:object error:&error];
    self.navigationItem.prompt = nil;
    if (!loaded) {
        [self showMessage:@"Metadata response error" message:[error localizedDescription]];
        return;
    }

    [_experiences release];
    _experiences = [loaded copy];
    NSMutableArray *rows = [NSMutableArray array];
    NSEnumerator *enumerator = [_experiences objectEnumerator];
    RLExperience *experience = nil;
    while ((experience = [enumerator nextObject])) {
        NSString *row = [NSString stringWithFormat:@"%@  ·  %ld playing",
            experience.name, (long)experience.playing];
        [rows addObject:row];
    }
    if ([rows count] == 0)
        [rows addObject:@"No experience metadata was returned."];
    [_allRows release];
    _allRows = [rows copy];
    [_visibleRows release];
    _visibleRows = [_allRows retain];
    [_tableView reloadData];
}

- (void)robloxAPI:(RLRobloxAPI *)api didFailWithError:(NSError *)error
{
    _awaitingMetadataAfterSearch = NO;
    self.navigationItem.prompt = nil;
    [self showMessage:@"Roblox request failed" message:[error localizedDescription]];
}

- (void)showMessage:(NSString *)title message:(NSString *)message
{
    UIAlertView *alert = [[[UIAlertView alloc] initWithTitle:title message:message
        delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil] autorelease];
    [alert show];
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
    cell.backgroundColor = [UIColor colorWithRed:0.10 green:0.27 blue:0.40 alpha:1.0];
    cell.textLabel.textColor = [UIColor whiteColor];
    cell.textLabel.font = [UIFont boldSystemFontOfSize:16.0];
    cell.detailTextLabel.text = _showDiagnostics ? @"Current build information" :
        @"Public metadata only — joining is not available";
    cell.detailTextLabel.textColor = [UIColor colorWithRed:0.78 green:0.85 blue:0.90 alpha:1.0];
    cell.selectionStyle = _showDiagnostics ? UITableViewCellSelectionStyleNone : UITableViewCellSelectionStyleBlue;
    cell.accessoryType = (!_showDiagnostics && [_experiences count] > 0) ?
        UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
    return cell;
}

- (void)searchBarSearchButtonClicked:(UISearchBar *)searchBar
{
    [searchBar resignFirstResponder];
    NSString *keyword = [[searchBar.text stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]] copy];
    if ([keyword length] == 0)
        return;

    NSURL *url = [RLDiscoveryAdapter searchURLForKeyword:keyword];
    [keyword release];
    if (!url) {
        [self showMessage:@"Search error" message:@"The search term could not be encoded."];
        return;
    }

    _awaitingMetadataAfterSearch = YES;
    [_api GETPublicJSONAtURL:url];
    self.navigationItem.prompt = @"Searching Roblox…";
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

    NSString *selectedRow = [_visibleRows objectAtIndex:indexPath.row];
    NSEnumerator *enumerator = [_experiences objectEnumerator];
    RLExperience *experience = nil;
    while ((experience = [enumerator nextObject])) {
        NSString *experienceRow = [NSString stringWithFormat:@"%@  ·  %ld playing",
            experience.name, (long)experience.playing];
        if ([experienceRow isEqualToString:selectedRow]) {
            NSString *details = [NSString stringWithFormat:
                @"Universe ID: %lld\\nRoot place ID: %lld\\nPlaying: %ld\\nMax players: %ld\\nVisits: %lld\\n\\nThis build only loads public metadata. It cannot launch or join a game yet.",
                experience.universeID, experience.rootPlaceID, (long)experience.playing,
                (long)experience.maxPlayers, experience.visits];
            [self showMessage:experience.name message:details];
            return;
        }
    }

    [self showMessage:@"Not connected"
        message:@"Only known-ID public metadata lookup is implemented. Global discovery, authentication, and the game engine are not connected."];
}

- (void)dealloc
{
    [_api cancel];
    _api.delegate = nil;
    [_api release];
    [_tableView release];
    [_searchBar release];
    [_allRows release];
    [_visibleRows release];
    [_experiences release];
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
    tabs.tabBar.tintColor = [UIColor colorWithRed:0.12 green:0.43 blue:0.69 alpha:1.0];
    tabs.tabBar.barStyle = UIBarStyleBlack;
    tabs.tabBar.translucent = NO;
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
