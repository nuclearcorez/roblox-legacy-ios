#import <Foundation/Foundation.h>

@protocol RLRobloxAPIRequestDelegate;

@interface RLRobloxAPI : NSObject {
    id<RLRobloxAPIRequestDelegate> _delegate;
    NSMutableData *_responseData;
}
@property(nonatomic, assign) id<RLRobloxAPIRequestDelegate> delegate;

// Fetches a public HTTPS JSON endpoint. The caller supplies a documented endpoint URL.
// This helper intentionally does not handle passwords, cookies, or authentication.
- (void)GETPublicJSONAtURL:(NSURL *)url;
@end

@protocol RLRobloxAPIRequestDelegate <NSObject>
- (void)robloxAPI:(RLRobloxAPI *)api didLoadJSON:(id)object;
- (void)robloxAPI:(RLRobloxAPI *)api didFailWithError:(NSError *)error;
@end
