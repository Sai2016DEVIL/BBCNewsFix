#import <Foundation/Foundation.h>
#import <substrate.h>

// Privacy-first diagnostics for the original BBC News 3.9.1 app.
// Query VALUES, headers, cookies, request bodies and response bodies are never written.

static NSString *BBCSafeURL(NSURL *url) {
    if (!url) return @"(no URL)";
    NSString *value = [url absoluteString] ?: @"(unavailable URL)";
    NSRange query = [value rangeOfString:@"?"];
    if (query.location != NSNotFound) value = [value substringToIndex:query.location];
    NSRange fragment = [value rangeOfString:@"#"];
    if (fragment.location != NSNotFound) value = [value substringToIndex:fragment.location];
    return value;
}

static NSString *BBCQueryKeys(NSURL *url) {
    NSString *value = [url absoluteString] ?: @"";
    NSRange question = [value rangeOfString:@"?"];
    if (question.location == NSNotFound) return @"(none)";
    NSString *query = [value substringFromIndex:question.location + 1];
    NSRange fragment = [query rangeOfString:@"#"];
    if (fragment.location != NSNotFound) query = [query substringToIndex:fragment.location];
    NSMutableArray *keys = [NSMutableArray array];
    for (NSString *pair in [query componentsSeparatedByString:@"&"]) {
        NSString *key = [[pair componentsSeparatedByString:@"="] firstObject];
        key = [key stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding] ?: key;
        if (key.length && ![keys containsObject:key]) [keys addObject:key];
    }
    return keys.count ? [keys componentsJoinedByString:@","] : @"(none)";
}

static void BBCWriteLog(NSString *message) {
    @synchronized([NSObject class]) {
        NSString *directory = [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Logs"];
        NSString *path = [directory stringByAppendingPathComponent:@"BBCNewsFix.log"];
        NSFileManager *manager = [NSFileManager defaultManager];
        [manager createDirectoryAtPath:directory withIntermediateDirectories:YES attributes:nil error:NULL];
        NSDictionary *attributes = [manager attributesOfItemAtPath:path error:NULL];
        unsigned long long size = [[attributes objectForKey:NSFileSize] unsignedLongLongValue];
        if (size > 512 * 1024) [@"" writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:NULL];
        if (![manager fileExistsAtPath:path]) [manager createFileAtPath:path contents:nil attributes:nil];
        NSString *line = [NSString stringWithFormat:@"%@ %@\n", [NSDate date], message ?: @""];
        NSData *data = [line dataUsingEncoding:NSUTF8StringEncoding];
        NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
        if (handle) {
            @try { [handle seekToEndOfFile]; [handle writeData:data]; [handle closeFile]; }
            @catch (NSException *exception) { [handle closeFile]; }
        }
        NSLog(@"[BBCNewsDiagnostic] %@", message);
    }
}

static void BBCLogRequest(NSURLRequest *request, NSString *source) {
    if (!request) return;
    BBCWriteLog([NSString stringWithFormat:@"REQUEST source=%@ %@ method=%@ queryKeys=%@ bodyBytes=%lu",
                 source ?: @"unknown", BBCSafeURL(request.URL), request.HTTPMethod ?: @"GET",
                 BBCQueryKeys(request.URL), (unsigned long)request.HTTPBody.length]);
}

static void BBCLogResponse(NSURLRequest *request, NSURLResponse *response, NSError *error, NSUInteger bytes, NSString *source) {
    NSInteger status = 0;
    NSString *type = @"(unknown)";
    NSString *redirect = @"(none)";
    if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
        NSHTTPURLResponse *http = (NSHTTPURLResponse *)response;
        status = http.statusCode;
        id header = [[http allHeaderFields] objectForKey:@"Content-Type"];
        if (header) type = [header description];
        id location = [[http allHeaderFields] objectForKey:@"Location"];
        if ([location isKindOfClass:[NSString class]]) redirect = BBCSafeURL([NSURL URLWithString:location]);
    }
    BBCWriteLog([NSString stringWithFormat:@"RESPONSE source=%@ %@ status=%ld type=%@ bytes=%lu redirect=%@ error=%@",
                 source ?: @"unknown", BBCSafeURL(request.URL), (long)status, type,
                 (unsigned long)bytes, redirect,
                 error ? [NSString stringWithFormat:@"%@ (%ld)", error.domain, (long)error.code] : @"none"]);
}

%hook NSURLConnection
- (id)initWithRequest:(NSURLRequest *)request delegate:(id)delegate {
    BBCLogRequest(request, @"NSURLConnection-init");
    return %orig;
}
- (id)initWithRequest:(NSURLRequest *)request delegate:(id)delegate startImmediately:(BOOL)startImmediately {
    BBCLogRequest(request, @"NSURLConnection-init-start");
    return %orig;
}
- (void)start {
    BBCLogRequest([self originalRequest], @"NSURLConnection-start");
    %orig;
}
+ (NSData *)sendSynchronousRequest:(NSURLRequest *)request returningResponse:(NSURLResponse **)response error:(NSError **)error {
    BBCLogRequest(request, @"NSURLConnection-sync");
    NSData *data = %orig;
    BBCLogResponse(request, response ? *response : nil, error ? *error : nil, data.length, @"NSURLConnection-sync");
    return data;
}
%end

%hook NSURLSession
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    BBCLogRequest(request, @"NSURLSession-data-completion");
    void (^wrapped)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
        BBCLogResponse(request, response, error, data.length, @"NSURLSession-data-completion");
        if (completionHandler) completionHandler(data, response, error);
    };
    return %orig(request, wrapped);
}
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))completionHandler {
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    BBCLogRequest(request, @"NSURLSession-URL-completion");
    void (^wrapped)(NSData *, NSURLResponse *, NSError *) = ^(NSData *data, NSURLResponse *response, NSError *error) {
        BBCLogResponse(request, response, error, data.length, @"NSURLSession-URL-completion");
        if (completionHandler) completionHandler(data, response, error);
    };
    return %orig(url, wrapped);
}
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request {
    BBCLogRequest(request, @"NSURLSession-data-delegate");
    return %orig(request);
}
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url {
    BBCLogRequest([NSURLRequest requestWithURL:url], @"NSURLSession-URL-delegate");
    return %orig(url);
}
%end

%hook NSURLSessionTask
- (void)resume {
    BBCLogRequest([self currentRequest], @"NSURLSessionTask-resume");
    %orig;
}
%end

%ctor {
    NSString *bundle = [[NSBundle mainBundle] bundleIdentifier] ?: @"unknown bundle";
    NSString *version = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"unknown version";
    BBCWriteLog([NSString stringWithFormat:@"BBC News Fix diagnostic v1.4.0 loaded for %@ version %@", bundle, version]);
}
