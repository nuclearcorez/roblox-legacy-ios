#import <Foundation/Foundation.h>

@protocol RLRobloxAPIRequestDelegate;

@interface RLRobloxAPI : NSObject {
    id<RLRobloxAPIRequestDelegate> _delegate;
    NSURLConnection *_connection;
    NSMutableData *_responseData;
}
@property(nonatomic, assign) id<RLRobloxAPIRequestDelegate> delegate;

// Fetches one public HTTPS JSON endpoint at a time. The caller supplies the URL.
// This helper intentionally does not handle passwords, cookies, or authentication.
- (void)GETPublicJSONAtURL:(NSURL *)url;
- (void)cancel;
@end

@protocol RLRobloxAPIRequestDelegate <NSObject>
- (void)robloxAPI:(RLRobloxAPI *)api didLoadJSON:(id)object;
- (void)robloxAPI:(RLRobloxAPI *)api didFailWithError:(NSError *)error;
@end
