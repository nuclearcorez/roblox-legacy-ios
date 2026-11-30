#import "RLRobloxAPI.h"

@implementation RLRobloxAPI
@synthesize delegate = _delegate;

- (void)GETPublicJSONAtURL:(NSURL *)url
{
    if (!url || ![[url scheme] isEqualToString:@"https"]) {
        NSError *error = [NSError errorWithDomain:@"RobloxLegacy"
                                             code:1
                                         userInfo:[NSDictionary dictionaryWithObject:@"Only HTTPS URLs are accepted."
                                                                              forKey:NSLocalizedDescriptionKey]];
        if ([_delegate respondsToSelector:@selector(robloxAPI:didFailWithError:)])
            [_delegate robloxAPI:self didFailWithError:error];
        return;
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url
                                                           cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                       timeoutInterval:20.0];
    [request setHTTPMethod:@"GET"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection connectionWithRequest:request delegate:self];
}

// NSURLConnection delegate methods are implemented in a private helper below.
// Keeping TLS validation at the system default is intentional.
- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response
{
    if (![response isKindOfClass:[NSHTTPURLResponse class]] ||
        [(NSHTTPURLResponse *)response statusCode] < 200 ||
        [(NSHTTPURLResponse *)response statusCode] >= 300) {
        NSError *error = [NSError errorWithDomain:@"RobloxLegacy" code:2
                                         userInfo:[NSDictionary dictionaryWithObject:@"Unexpected HTTP response."
                                                                              forKey:NSLocalizedDescriptionKey]];
        if ([_delegate respondsToSelector:@selector(robloxAPI:didFailWithError:)])
            [_delegate robloxAPI:self didFailWithError:error];
    }
}

@end
