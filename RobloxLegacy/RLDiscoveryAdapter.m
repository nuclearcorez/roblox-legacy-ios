#import "RLDiscoveryAdapter.h"
#import "RLExperience.h"

@implementation RLDiscoveryAdapter

+ (NSURL *)metadataURLForUniverseIDs:(NSArray *)universeIDs
{
    if (![universeIDs isKindOfClass:[NSArray class]] || [universeIDs count] == 0)
        return nil;

    NSMutableArray *validatedIDs = [NSMutableArray array];
    for (id value in universeIDs) {
        if (![value respondsToSelector:@selector(longLongValue)])
            return nil;
        long long identifier = [value longLongValue];
        if (identifier <= 0)
            return nil;
        [validatedIDs addObject:[NSString stringWithFormat:@"%lld", identifier]];
    }

    NSString *joinedIDs = [validatedIDs componentsJoinedByString:@","];
    NSString *urlString = [NSString stringWithFormat:
        @"https://games.roblox.com/v1/games?universeIds=%@", joinedIDs];
    return [NSURL URLWithString:urlString];
}

+ (NSArray *)experiencesFromMetadataResponse:(id)response error:(NSError **)error
{
    if (![response isKindOfClass:[NSDictionary class]]) {
        if (error) *error = [NSError errorWithDomain:@"RobloxLegacy.Discovery" code:1
            userInfo:[NSDictionary dictionaryWithObject:@"Expected a JSON object response."
                                                 forKey:NSLocalizedDescriptionKey]];
        return nil;
    }

    id rows = [response objectForKey:@"data"];
    if (![rows isKindOfClass:[NSArray class]]) {
        if (error) *error = [NSError errorWithDomain:@"RobloxLegacy.Discovery" code:2
            userInfo:[NSDictionary dictionaryWithObject:@"The metadata response has no data array."
                                                 forKey:NSLocalizedDescriptionKey]];
        return nil;
    }

    NSMutableArray *experiences = [NSMutableArray array];
    for (id row in rows) {
        RLExperience *experience = [RLExperience experienceFromDictionary:row];
        if (experience)
            [experiences addObject:experience];
    }
    return experiences;
}
@end
