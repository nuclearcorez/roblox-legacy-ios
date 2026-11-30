#import <Foundation/Foundation.h>

@interface RLDiscoveryAdapter : NSObject
// Builds an unauthenticated Roblox omni-search URL for a keyword.
+ (NSURL *)searchURLForKeyword:(NSString *)keyword;

// Extracts universe IDs from the nested omni-search response.
+ (NSArray *)universeIDsFromSearchResponse:(id)response;

// Builds the public experience-metadata URL for known universe IDs.
// This is metadata lookup, not the global Discover feed.
+ (NSURL *)metadataURLForUniverseIDs:(NSArray *)universeIDs;

// Converts the documented /v1/games response's "data" array into RLExperience objects.
// Invalid rows are skipped; malformed top-level responses return an error.
+ (NSArray *)experiencesFromMetadataResponse:(id)response error:(NSError **)error;
@end
