#import "RLDiscoveryAdapter.h"
#import "RLExperience.h"

static void RLCollectUniverseIDs(id value, NSMutableArray *results)
{
    if ([value isKindOfClass:[NSArray class]]) {
        for (id child in (NSArray *)value)
            RLCollectUniverseIDs(child, results);
        return;
    }
    if (![value isKindOfClass:[NSDictionary class]])
        return;

    NSDictionary *dictionary = (NSDictionary *)value;
    id name = [dictionary objectForKey:@"name"];
    id identifier = [dictionary objectForKey:@"universeId"];
    if (!identifier) identifier = [dictionary objectForKey:@"universeID"];
    if (!identifier) identifier = [dictionary objectForKey:@"id"];

    if ([name isKindOfClass:[NSString class]] &&
        [identifier respondsToSelector:@selector(longLongValue)]) {
        long long number = [identifier longLongValue];
        if (number > 0) {
            NSNumber *candidate = [NSNumber numberWithLongLong:number];
            if (![results containsObject:candidate])
                [results addObject:candidate];
        }
    }

    for (id child in [dictionary allValues])
        RLCollectUniverseIDs(child, results);
}

@implementation RLDiscoveryAdapter

+ (NSURL *)searchURLForKeyword:(NSString *)keyword
{
    if (![keyword isKindOfClass:[NSString class]] || [keyword length] == 0)
        return nil;
    NSString *escaped = [keyword stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    if (![escaped length])
        return nil;
    NSString *urlString = [NSString stringWithFormat:
        @"https://apis.roblox.com/search-api/omni-search?SearchQuery=%@&SessionId=robloxlegacy-ios&pageType=all",
        escaped];
    return [NSURL URLWithString:urlString];
}

+ (NSArray *)universeIDsFromSearchResponse:(id)response
{
    NSMutableArray *results = [NSMutableArray array];
    RLCollectUniverseIDs(response, results);
    if ([results count] > 10)
        return [results subarrayWithRange:NSMakeRange(0, 10)];
    return results;
}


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
