#import "RLRobloxAPI.h"

@interface RLRobloxAPI ()
- (void)notifyFailure:(NSError *)error;
@end

@implementation RLRobloxAPI
@synthesize delegate = _delegate;

- (void)GETPublicJSONAtURL:(NSURL *)url
{
    if (!url || ![[url scheme] isEqualToString:@"https"]) {
        NSError *error = [NSError errorWithDomain:@"RobloxLegacy" code:1
                                         userInfo:[NSDictionary dictionaryWithObject:@"Only HTTPS URLs are accepted."
                                                                              forKey:NSLocalizedDescriptionKey]];
        [self notifyFailure:error];
        return;
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url
                                                           cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                                       timeoutInterval:20.0];
    [request setHTTPMethod:@"GET"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];
    [NSURLConnection connectionWithRequest:request delegate:self];
}

- (void)notifyFailure:(NSError *)error
{
    if ([_delegate respondsToSelector:@selector(robloxAPI:didFailWithError:)])
        [_delegate robloxAPI:self didFailWithError:error];
}

// Default platform TLS and certificate validation are deliberately retained.
- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response
{
    if (![response isKindOfClass:[NSHTTPURLResponse class]]) {
        [self notifyFailure:[NSError errorWithDomain:@"RobloxLegacy" code:2
                                             userInfo:[NSDictionary dictionaryWithObject:@"Invalid HTTP response."
                                                                                  forKey:NSLocalizedDescriptionKey]]];
        [connection cancel];
        return;
    }

    NSInteger status = [(NSHTTPURLResponse *)response statusCode];
    if (status < 200 || status >= 300) {
        NSString *message = [NSString stringWithFormat:@"HTTP request failed (status %ld).", (long)status];
        [self notifyFailure:[NSError errorWithDomain:@"RobloxLegacy" code:status
                                             userInfo:[NSDictionary dictionaryWithObject:message
                                                                                  forKey:NSLocalizedDescriptionKey]]];
        [connection cancel];
        return;
    }

    // A response body is accumulated by the connection delegate below.
    if (_responseData) {
        [_responseData release];
        _responseData = nil;
    }
    _responseData = [[NSMutableData alloc] init];
}

- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data
{
    if (_responseData)
        [_responseData appendData:data];
}

- (void)connectionDidFinishLoading:(NSURLConnection *)connection
{
    NSError *error = nil;
    id object = [NSJSONSerialization JSONObjectWithData:_responseData
                                                options:NSJSONReadingAllowFragments
                                                  error:&error];
    [_responseData release];
    _responseData = nil;

    if (error) {
        [self notifyFailure:error];
        return;
    }

    if ([_delegate respondsToSelector:@selector(robloxAPI:didLoadJSON:)])
        [_delegate robloxAPI:self didLoadJSON:object];
}

- (void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error
{
    [_responseData release];
    _responseData = nil;
    [self notifyFailure:error];
}

- (void)dealloc
{
    [_responseData release];
    [super dealloc];
}
@end
