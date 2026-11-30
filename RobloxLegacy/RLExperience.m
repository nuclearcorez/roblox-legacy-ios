#import "RLExperience.h"

@implementation RLExperience
@synthesize universeID = _universeID;
@synthesize rootPlaceID = _rootPlaceID;
@synthesize name = _name;
@synthesize experienceDescription = _experienceDescription;
@synthesize playing = _playing;
@synthesize maxPlayers = _maxPlayers;
@synthesize visits = _visits;

+ (RLExperience *)experienceFromDictionary:(NSDictionary *)dictionary
{
    if (![dictionary isKindOfClass:[NSDictionary class]])
        return nil;

    id universeValue = [dictionary objectForKey:@"id"];
    id nameValue = [dictionary objectForKey:@"name"];
    if (![universeValue respondsToSelector:@selector(longLongValue)] ||
        ![nameValue isKindOfClass:[NSString class]] || [nameValue length] == 0)
        return nil;

    long long universeID = [universeValue longLongValue];
    if (universeID <= 0)
        return nil;

    RLExperience *experience = [[[RLExperience alloc] init] autorelease];
    experience.universeID = universeID;
    id rootPlaceValue = [dictionary objectForKey:@"rootPlaceId"];
    if ([rootPlaceValue respondsToSelector:@selector(longLongValue)])
        experience.rootPlaceID = [rootPlaceValue longLongValue];

    experience.name = nameValue;
    id descriptionValue = [dictionary objectForKey:@"description"];
    experience.experienceDescription = [descriptionValue isKindOfClass:[NSString class]] ?
        descriptionValue : @"";

    id playingValue = [dictionary objectForKey:@"playing"];
    if ([playingValue respondsToSelector:@selector(integerValue)])
        experience.playing = [playingValue integerValue];

    id maxPlayersValue = [dictionary objectForKey:@"maxPlayers"];
    if ([maxPlayersValue respondsToSelector:@selector(integerValue)])
        experience.maxPlayers = [maxPlayersValue integerValue];

    id visitsValue = [dictionary objectForKey:@"visits"];
    if ([visitsValue respondsToSelector:@selector(longLongValue)])
        experience.visits = [visitsValue longLongValue];

    return experience;
}

- (void)dealloc
{
    [_name release];
    [_experienceDescription release];
    [super dealloc];
}
@end
