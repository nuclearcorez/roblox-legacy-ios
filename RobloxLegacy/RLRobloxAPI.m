#import "RLRobloxAPI.h"

static const NSUInteger RLRobloxAPIMaxResponseBytes = 2 * 1024 * 1024;

@interface RLRobloxAPI ()
- (void)notifyFailure:(NSError *)error;
- (void)finishConnection:(NSURLConnection *)connection;
- (NSError *)errorWithCode:(NSInteger)code message:(NSString *)message;
@end

@implementation RLRobloxAPI
@synthesize delegate = _delegate;

- (NSError *)errorWithCode:(NSInteger)code message:(NSString *)message
{
    return [NSError errorWithDomain:@"RobloxLegacy.Network" code:code
        userInfo:[NSDictionary dictionaryWithObject:message
                                             forKey:NSLocalizedDescriptionKey]];
}

- (void)GETPublicJSONAtURL:(NSURL *)url
{
    [self cancel];

    if (!url || ![[url scheme] isEqualToString:@"https"] || ![[url host] length]) {
        [self notifyFailure:[self errorWithCode:1
            message:@"A valid HTTPS URL is required."]];
        return;
    }

    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url
        cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:20.0];
    [request setHTTPMethod:@"GET"];
    [request setValue:@"application/json" forHTTPHeaderField:@"Accept"];

    // NSURLConnection uses the platform's normal TLS and certificate validation.
    _connection = [[NSURLConnection alloc] initWithRequest:request
        delegate:self startImmediately:YES];
    if (!_connection) {
        [self notifyFailure:[self errorWithCode:2
            message:@"The HTTPS request could not be started."]];
    }
}

- (void)cancel
{
    if (_connection) {
        [_connection cancel];
        [_connection release];
        _connection = nil;
    }
    [_responseData release];
    _responseData = nil;
}

- (void)finishConnection:(NSURLConnection *)connection
{
    if (_connection == connection) {
        [_connection release];
        _connection = nil;
    }
}

- (void)notifyFailure:(NSError *)error
{
    if ([_delegate respondsToSelector:@selector(robloxAPI:didFailWithError:)])
        [_delegate robloxAPI:self didFailWithError:error];
}

- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response
{
    if (![response isKindOfClass:[NSHTTPURLResponse class]]) {
        [connection cancel];
        [self finishConnection:connection];
        [self notifyFailure:[self errorWithCode:3 message:@"Invalid HTTP response."]];
        return;
    }

    NSInteger status = [(NSHTTPURLResponse *)response statusCode];
    if (status < 200 || status >= 300) {
        NSString *message = [NSString stringWithFormat:
            @"HTTP request failed (status %ld).", (long)status];
        [connection cancel];
        [self finishConnection:connection];
        [self notifyFailure:[self errorWithCode:status message:message]];
        return;
    }

    long long expectedLength = [response expectedContentLength];
    if (expectedLength > (long long)RLRobloxAPIMaxResponseBytes) {
        [connection cancel];
        [self finishConnection:connection];
        [self notifyFailure:[self errorWithCode:4
            message:@"The JSON response exceeds the 2 MiB safety limit."]];
        return;
    }

    [_responseData release];
    _responseData = [[NSMutableData alloc] init];
}

- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data
{
    if (!_responseData)
        return;

    if ([_responseData length] + [data length] > RLRobloxAPIMaxResponseBytes) {
        [connection cancel];
        [self finishConnection:connection];
        [_responseData release];
        _responseData = nil;
        [self notifyFailure:[self errorWithCode:4
            message:@"The JSON response exceeds the 2 MiB safety limit."]];
        return;
    }

    [_responseData appendData:data];
}

- (void)connectionDidFinishLoading:(NSURLConnection *)connection
{
    NSError *error = nil;
    id object = nil;
    if (_responseData) {
        object = [NSJSONSerialization JSONObjectWithData:_responseData
            options:NSJSONReadingAllowFragments error:&error];
    } else {
        error = [self errorWithCode:5 message:@"The server returned an empty response."];
    }

    [_responseData release];
    _responseData = nil;
    [self finishConnection:connection];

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
    [self finishConnection:connection];
    [self notifyFailure:error];
}

- (void)dealloc
{
    [self cancel];
    [super dealloc];
}
@end
