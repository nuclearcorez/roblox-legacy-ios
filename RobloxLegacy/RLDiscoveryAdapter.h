#import <Foundation/Foundation.h>

@interface RLDiscoveryAdapter : NSObject
// Builds the public experience-metadata URL for known universe IDs.
// This is metadata lookup, not the global Discover feed.
+ (NSURL *)metadataURLForUniverseIDs:(NSArray *)universeIDs;

// Converts the documented /v1/games response's "data" array into RLExperience objects.
// Invalid rows are skipped; malformed top-level responses return an error.
+ (NSArray *)experiencesFromMetadataResponse:(id)response error:(NSError **)error;
@end
