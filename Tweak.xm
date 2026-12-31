// FBGraphQLLog - inject vao com.facebook.Facebook.
// Hook tang request (NSURLSession / NSMutableURLRequest), bat request GraphQL co
// "fb_api_req_friendly_name" / "doc_id", luu vao buffer RAM. Phuc vu qua localhost
// 127.0.0.1:46981: GET / -> dump cac request da bat; GET /clear -> xoa buffer.
// Chi de LAY doc_id + variables thuc cua app (comment/react...). Khong sua gi cua app.
#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <sys/socket.h>
#import <netinet/in.h>
#import <unistd.h>
#import <errno.h>
#import <string.h>

static const int kPort = 46981;
static NSMutableArray<NSString *> *gCap;
static NSObject *gLock;

static void addEntry(NSString *entry) {
    @synchronized(gLock) {
        if (!gCap) gCap = [NSMutableArray array];
        [gCap addObject:entry];
        while (gCap.count > 150) [gCap removeObjectAtIndex:0];
    }
}

// Log request FB o tang dung params (TRUOC transport C++/QUIC): params chua
// doc_id + fb_api_req_friendly_name + variables.
static void recordReq(NSString *path, NSString *fn, id params) {
    @try {
        NSMutableString *s = [NSMutableString string];
        [s appendFormat:@"friendlyName=%@\npath=%@\n", fn ?: @"?", path ?: @"?"];
        if ([params isKindOfClass:[NSDictionary class]]) {
            for (id k in (NSDictionary *)params) {
                id v = ((NSDictionary *)params)[k];
                NSString *vs = [v isKindOfClass:[NSString class]] ? v : [v description];
                if (vs.length > 6000) vs = [vs substringToIndex:6000];
                [s appendFormat:@"  %@ = %@\n", k, vs];
            }
        } else if (params) {
            NSString *vs = [params description];
            if (vs.length > 6000) vs = [vs substringToIndex:6000];
            [s appendFormat:@"  params = %@\n", vs];
        }
        addEntry([NSString stringWithFormat:@"==== %@ [REQ]\n%@\n", [NSDate date], s]);
    } @catch (__unused NSException *e) {}
}

// Swizzle initWithPath:parameters:httpMethod:friendlyName:callerClass: tren
// FBNetworkerRequest / FBGraphRequest (tra class theo TEN -> khong enum, ne RASP).
static IMP gOrigInit = NULL;
static id hookedInit(id self, SEL _cmd, NSString *path, id params, NSString *httpMethod, NSString *fn, id callerClass) {
    recordReq(path, fn, params);
    return ((id (*)(id, SEL, NSString *, id, NSString *, NSString *, id))gOrigInit)(self, _cmd, path, params, httpMethod, fn, callerClass);
}

// Log GraphQL query o tang dung query (name + variables), TRUOC Tigon/QUIC.
static void recordQuery(NSString *name, long opType, id params) {
    @try {
        NSMutableString *s = [NSMutableString string];
        [s appendFormat:@"queryName=%@  opType=%ld\n", name ?: @"?", opType];
        if ([params isKindOfClass:[NSDictionary class]]) {
            for (id k in (NSDictionary *)params) {
                id v = ((NSDictionary *)params)[k];
                NSString *vs = [v isKindOfClass:[NSString class]] ? v : [v description];
                if (vs.length > 8000) vs = [vs substringToIndex:8000];
                [s appendFormat:@"  %@ = %@\n", k, vs];
            }
        } else if (params) {
            NSString *vs = [params description];
            if (vs.length > 8000) vs = [vs substringToIndex:8000];
            [s appendFormat:@"  params = %@\n", vs];
        }
        addEntry([NSString stringWithFormat:@"==== %@ [GQL]\n%@\n", [NSDate date], s]);
    } @catch (__unused NSException *e) {}
}

static IMP gOrigQuery = NULL;
static id hookedQuery(id self, SEL _cmd, NSString *name, long opType, id nameHash, id params) {
    recordQuery(name, opType, params);
    return ((id (*)(id, SEL, NSString *, long, id, id))gOrigQuery)(self, _cmd, name, opType, nameHash, params);
}

static BOOL dataHasMarker(NSData *d) {
    if (d.length == 0 || d.length > 3000000) return NO;
    static NSData *m1, *m2;
    if (!m1) {
        m1 = [@"fb_api_req_friendly_name" dataUsingEncoding:NSUTF8StringEncoding];
        m2 = [@"doc_id" dataUsingEncoding:NSUTF8StringEncoding];
    }
    if ([d rangeOfData:m1 options:0 range:NSMakeRange(0, d.length)].location != NSNotFound) return YES;
    if ([d rangeOfData:m2 options:0 range:NSMakeRange(0, d.length)].location != NSNotFound) return YES;
    return NO;
}

static void record(NSString *url, NSData *body) {
    @try {
        if (!body.length || !dataHasMarker(body)) return;
        NSString *s = [[NSString alloc] initWithData:body encoding:NSUTF8StringEncoding];
        if (!s) s = [[NSString alloc] initWithData:body encoding:NSASCIIStringEncoding];
        if (!s.length) return;
        if (s.length > 12000) s = [s substringToIndex:12000];
        addEntry([NSString stringWithFormat:@"==== %@ [URL]\nURL: %@\n%@\n\n", [NSDate date], url ?: @"?", s]);
    } @catch (__unused NSException *e) {}
}

static NSData *bodyOf(NSURLRequest *req, NSData *fromData) {
    if (fromData.length) return fromData;
    @try { if (req.HTTPBody.length) return req.HTTPBody; } @catch (__unused NSException *e) {}
    return nil;
}

%hook NSURLSession
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request {
    @try { record(request.URL.absoluteString, bodyOf(request, nil)); } @catch (__unused NSException *e) {}
    return %orig;
}
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))ch {
    @try { record(request.URL.absoluteString, bodyOf(request, nil)); } @catch (__unused NSException *e) {}
    return %orig;
}
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData {
    @try { record(request.URL.absoluteString, bodyOf(request, bodyData)); } @catch (__unused NSException *e) {}
    return %orig;
}
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)bodyData completionHandler:(void (^)(NSData *, NSURLResponse *, NSError *))ch {
    @try { record(request.URL.absoluteString, bodyOf(request, bodyData)); } @catch (__unused NSException *e) {}
    return %orig;
}
%end

%hook NSMutableURLRequest
- (void)setHTTPBody:(NSData *)body {
    @try { record(self.URL.absoluteString, body); } @catch (__unused NSException *e) {}
    %orig;
}
%end

// ===== Tang GraphQL SERVICE (Tigon/Pando) — bat mutation KHONG qua NSURLSession (vd TAO PAGE) =====
// Introspect object op qua KVC + quet property (doc/query/variable) -> lay docID + variables du class gi.
static NSString *introspectGQL(id obj) {
    if (!obj) return nil;
    NSMutableString *s = [NSMutableString string];
    static NSArray *keys;
    if (!keys) keys = @[@"queryID",@"queryName",@"operationName",@"operationType",@"nameHash",
                        @"docID",@"clientDocID",@"persistedQueryID",@"friendlyName",@"analyticsName",@"requestName",
                        @"variables",@"queryParameters",@"serializedVariables",@"params",@"parameters",
                        @"inputData",@"input",@"query",@"configuration"];
    for (NSString *k in keys) {
        @try {
            id v = [obj valueForKey:k];
            if (v) {
                NSString *vs = [v isKindOfClass:[NSString class]] ? v : [v description];
                if (vs.length > 8000) vs = [vs substringToIndex:8000];
                [s appendFormat:@"  %@ = %@\n", k, vs];
            }
        } @catch (__unused NSException *e) {}
    }
    @try {
        unsigned int n = 0; objc_property_t *pl = class_copyPropertyList(object_getClass(obj), &n);
        for (unsigned int i = 0; i < n; i++) {
            NSString *name = [NSString stringWithUTF8String:property_getName(pl[i])];
            NSString *low = name.lowercaseString;
            if ([low containsString:@"doc"] || [low containsString:@"quer"] || [low containsString:@"variabl"] ||
                [low containsString:@"friendly"] || [low containsString:@"mutation"] || [low containsString:@"param"]) {
                @try {
                    id v = [obj valueForKey:name];
                    if (v) {
                        NSString *vs = [v isKindOfClass:[NSString class]] ? v : [v description];
                        if (vs.length > 4000) vs = [vs substringToIndex:4000];
                        [s appendFormat:@"  [p]%@ = %@\n", name, vs];
                    }
                } @catch (__unused NSException *e) {}
            }
        }
        if (pl) free(pl);
    } @catch (__unused NSException *e) {}
    return s.length ? s : nil;
}
static void recordObj(NSString *tag, id obj) {
    @try {
        NSString *info = introspectGQL(obj);
        NSString *cls = obj ? NSStringFromClass(object_getClass(obj)) : @"nil";
        addEntry([NSString stringWithFormat:@"==== %@ [%@] class=%@\n%@\n", [NSDate date], tag, cls, info ?: @"(no gql props)"]);
    } @catch (__unused NSException *e) {}
}

// Class service (FBGraphQLService/Tigon/Pando) KHONG ton tai -> cac hook cu vo hieu.
// Pipeline THUC: FBGraphQLRequest (co -queryID = doc_id) boc FBGraphQLQuery (co -queryName + -parameters = variables).
// LOC theo ten query de CHI lam viec nang voi ung vien tao-page (tranh crash do volume feed + watchdog).
static NSString *gqlName(id query, id qnArg) {
    if ([qnArg isKindOfClass:[NSString class]]) return qnArg;
    @try { id n = [query valueForKey:@"queryName"]; if ([n isKindOfClass:[NSString class]]) return n; } @catch (__unused NSException *e) {}
    return nil;
}
static BOOL isCandidateName(NSString *name) {
    if (!name.length) return NO;
    NSString *l = name.lowercaseString;
    return [l containsString:@"page"] || [l containsString:@"creat"] ||
           [l containsString:@"profileplus"] || [l containsString:@"profile_plus"] ||
           [l containsString:@"newpage"] || [l containsString:@"compose"];
}
static NSString *lite(id v, NSUInteger cap) {
    if (!v) return @"nil";
    @try {
        NSString *s = [v isKindOfClass:[NSString class]] ? v : [v description];
        if (s.length > cap) s = [s substringToIndex:cap];
        return s ?: @"nil";
    } @catch (__unused NSException *e) { return @"(desc-ex)"; }
}
%hook FBGraphQLRequest
- (id)initWithQuery:(id)query queryName:(id)qn callerClass:(id)cc {
    id r = %orig;
    @try {
        NSString *name = gqlName(query, qn);
        if (isCandidateName(name)) {
            id obj = r ?: self;
            NSString *docid=@"?", *params=@"?", *optype=@"?";
            @try { docid  = lite([obj valueForKey:@"queryID"], 400); } @catch (__unused NSException *e) {}
            @try { params = lite([query valueForKey:@"parameters"], 12000); } @catch (__unused NSException *e) {}
            @try { optype = lite([query valueForKey:@"operationType"], 40); } @catch (__unused NSException *e) {}
            addEntry([NSString stringWithFormat:@"==== %@ [GQLREQ]\nqueryName=%@\ndocID=%@\nopType=%@\nvariables=%@\n\n",
                      [NSDate date], name, docid, optype, params]);
        }
    } @catch (__unused NSException *e) {}
    return r;
}
%end
%hook FBGraphQLQuery
- (id)initWithParameters:(id)p configuration:(id)cfg initInfo:(id)ii {
    id r = %orig;
    @try {
        NSString *name = gqlName(r ?: self, nil);
        if (isCandidateName(name)) {
            NSString *docid=@"?";
            @try { docid = lite([cfg valueForKey:@"documentID"], 400); } @catch (__unused NSException *e) {}
            if ([docid isEqualToString:@"nil"] || [docid isEqualToString:@"?"]) { @try { docid = lite([cfg valueForKey:@"persistIDHash"], 400); } @catch (__unused NSException *e) {} }
            addEntry([NSString stringWithFormat:@"==== %@ [GQLQ]\nqueryName=%@\ncfgClass=%@\ncfgDocID=%@\nvariables=%@\n\n",
                      [NSDate date], name, cfg ? NSStringFromClass(object_getClass(cfg)) : @"nil", docid, lite(p, 12000)]);
        }
    } @catch (__unused NSException *e) {}
    return r;
}
%end

// ===== Runtime discovery (AN TOAN) =====
// /names: chi liet ke TEN class khop filter (chi goi class_getName -> rui ro thap, KHONG enum method).
// Full-method-enum trong 1 vong lap toan bo class lam crash FB (signal, @try khong bat duoc).
static NSString *dumpNames(void) {
    @try {
        NSMutableString *s = [NSMutableString string];
        unsigned int total = objc_getClassList(NULL, 0);
        if (!total) return @"(0 classes)";
        Class *list = (Class *)malloc(sizeof(Class) * total);
        total = objc_getClassList(list, total);
        int hit = 0;
        for (unsigned int i = 0; i < total; i++) {
            const char *cn = class_getName(list[i]);
            if (!cn) continue;
            NSString *name = [NSString stringWithUTF8String:cn];
            if (!name) continue;
            NSString *low = name.lowercaseString;
            BOOL want = ([low containsString:@"graphql"] && ([low containsString:@"service"] ||
                         [low containsString:@"executor"] || [low containsString:@"mutation"] ||
                         [low containsString:@"dispatch"] || [low containsString:@"request"]))
                     || [low containsString:@"pandographql"] || [low containsString:@"tigongraphql"]
                     || ([low containsString:@"page"] && [low containsString:@"creat"] && [low containsString:@"mutat"]);
            if (!want) continue;
            [s appendFormat:@"%@\n", name];
            hit++;
        }
        free(list);
        return hit ? s : @"(no matching class names)";
    } @catch (NSException *e) { return [NSString stringWithFormat:@"ERR %@", e]; }
}
// /m?c=ClassName: dump selector cua DUNG 1 class (objc_getClass theo ten -> khong enum toan bo).
static NSString *dumpMethodsOf(NSString *clsName) {
    if (!clsName.length) return @"(empty class name)";
    @try {
        Class cls = objc_getClass(clsName.UTF8String);
        if (!cls) return [NSString stringWithFormat:@"(no class %@)", clsName];
        NSMutableString *s = [NSMutableString stringWithFormat:@"==== %@ (instance)\n", clsName];
        unsigned int mc = 0;
        Method *ml = class_copyMethodList(cls, &mc);
        for (unsigned int j = 0; j < mc; j++)
            [s appendFormat:@"  -%@\n", NSStringFromSelector(method_getName(ml[j]))];
        if (ml) free(ml);
        [s appendFormat:@"==== %@ (class)\n", clsName];
        unsigned int cmc = 0;
        Method *cml = class_copyMethodList(object_getClass(cls), &cmc);
        for (unsigned int j = 0; j < cmc; j++)
            [s appendFormat:@"  +%@\n", NSStringFromSelector(method_getName(cml[j]))];
        if (cml) free(cml);
        return s;
    } @catch (NSException *e) { return [NSString stringWithFormat:@"ERR %@", e]; }
}
// Trich gia tri query param ?c= tu request line "GET /m?c=FBFoo HTTP/1.1"
static NSString *queryParam(const char *buf, const char *key) {
    const char *p = strstr(buf, key);
    if (!p) return nil;
    p += strlen(key);
    const char *e = p;
    while (*e && *e != ' ' && *e != '&' && *e != '\r' && *e != '\n') e++;
    return [[NSString alloc] initWithBytes:p length:(e - p) encoding:NSUTF8StringEncoding];
}

static void sendResponse(int fd, int status, NSString *body) {
    body = body ?: @"";
    NSData *b = [body dataUsingEncoding:NSUTF8StringEncoding];
    NSString *head = [NSString stringWithFormat:
        @"HTTP/1.1 %d %@\r\nContent-Type: text/plain; charset=utf-8\r\nContent-Length: %lu\r\nConnection: close\r\n\r\n",
        status, (status == 200 ? @"OK" : @"Service Unavailable"), (unsigned long)b.length];
    NSData *h = [head dataUsingEncoding:NSUTF8StringEncoding];
    send(fd, h.bytes, h.length, 0);
    if (b.length) send(fd, b.bytes, b.length, 0);
}

static void serverLoop(void) {
    for (;;) {
        int fd = socket(AF_INET, SOCK_STREAM, 0);
        if (fd < 0) { sleep(3); continue; }
        int yes = 1;
        setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));
        struct sockaddr_in addr; memset(&addr, 0, sizeof(addr));
        addr.sin_family = AF_INET;
        addr.sin_port = htons((uint16_t)kPort);
        addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
        if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) { close(fd); sleep(3); continue; }
        if (listen(fd, 4) < 0) { close(fd); sleep(3); continue; }
        for (;;) {
            int c = accept(fd, NULL, NULL);
            if (c < 0) { if (errno == EINTR) continue; break; }
            int on = 1; setsockopt(c, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof(on));
            @autoreleasepool {
                char buf[1024]; memset(buf, 0, sizeof(buf));
                (void)recv(c, buf, sizeof(buf) - 1, 0);
                BOOL doClear = (strstr(buf, "/clear") != NULL);
                BOOL doNames = (strstr(buf, "/names") != NULL);
                BOOL doMeth  = (strstr(buf, "/m?c=") != NULL);
                NSString *out;
                if (doNames) { out = dumpNames(); sendResponse(c, 200, out); close(c); continue; }
                if (doMeth)  { out = dumpMethodsOf(queryParam(buf, "c=")); sendResponse(c, 200, out); close(c); continue; }
                @synchronized(gLock) {
                    if (doClear) { [gCap removeAllObjects]; out = @"CLEARED\n"; }
                    else {
                        NSUInteger n = gCap.count;
                        out = n ? [NSString stringWithFormat:@"captured=%lu\n\n%@", (unsigned long)n, [gCap componentsJoinedByString:@""]]
                                : @"captured=0 (chua bat duoc request GraphQL nao)\n";
                    }
                }
                sendResponse(c, 200, out);
            }
            close(c);
        }
        close(fd);
        sleep(2);
    }
}

%ctor {
    @autoreleasepool {
        gLock = [NSObject new];
        gCap = [NSMutableArray array];
        // Swizzle init cua request FB (bat doc_id+variables truoc transport)
        @try {
            SEL sel = NSSelectorFromString(@"initWithPath:parameters:httpMethod:friendlyName:callerClass:");
            const char *cands[] = { "FBNetworkerRequest", "FBGraphRequest", NULL };
            for (int i = 0; cands[i]; i++) {
                Class cls = objc_getClass(cands[i]);
                if (!cls) continue;
                Method m = class_getInstanceMethod(cls, sel);
                if (!m) continue;
                gOrigInit = method_getImplementation(m);
                method_setImplementation(m, (IMP)hookedInit);
                break;
            }
        } @catch (__unused NSException *e) {}
        // Hook base init cua GraphQL query (bat qua subclass -> catch tat ca)
        @try {
            SEL qsel = NSSelectorFromString(@"initWithQueryName:operationType:nameHash:parameters:");
            const char *qc[] = { "FBCommentCreateMutation", "FBActorSubscribeCoreMutation",
                                 "FBGraphQLQueryBuilder", "FBGraphQLQuery", "FBGraphRequest",
                                 "FBRequest", "FBGraphQLRequest", NULL };
            for (int i = 0; qc[i]; i++) {
                Class c = objc_getClass(qc[i]);
                if (!c) continue;
                Method m = class_getInstanceMethod(c, qsel);
                if (!m) continue;
                gOrigQuery = method_getImplementation(m);
                method_setImplementation(m, (IMP)hookedQuery);
                break;
            }
        } @catch (__unused NSException *e) {}
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{ serverLoop(); });
    }
}
