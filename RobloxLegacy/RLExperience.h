#import <Foundation/Foundation.h>

@interface RLExperience : NSObject {
    long long _universeID;
    long long _rootPlaceID;
    NSString *_name;
    NSString *_experienceDescription;
    NSInteger _playing;
    NSInteger _maxPlayers;
    long long _visits;
}
@property(nonatomic, assign) long long universeID;
@property(nonatomic, assign) long long rootPlaceID;
@property(nonatomic, copy) NSString *name;
@property(nonatomic, copy) NSString *experienceDescription;
@property(nonatomic, assign) NSInteger playing;
@property(nonatomic, assign) NSInteger maxPlayers;
@property(nonatomic, assign) long long visits;

// Returns nil when the response row has no valid universe ID or name.
+ (RLExperience *)experienceFromDictionary:(NSDictionary *)dictionary;
@end
