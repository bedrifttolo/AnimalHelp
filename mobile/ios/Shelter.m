// Sign-in and the diamond shop, for iPhone and iPad. The game writes Documents/ask.json, this file answers with
// Documents/answer-<n>.json, and the game deletes each answer as soon as it is read. Films are in Ads.m.
@import AuthenticationServices;
@import CommonCrypto;
@import Foundation;
@import StoreKit;
@import Security;
@import UIKit;

@interface PawShelter : NSObject <ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding, ASWebAuthenticationPresentationContextProviding, SKPaymentTransactionObserver, SKProductsRequestDelegate>
@end

// In Ads.m.
@interface PawAds : NSObject
+ (PawAds *)one;
- (void)show:(NSString *)unit user:(NSString *)user ticket:(NSString *)ticket answer:(void (^)(NSString *))answer;
@end

@implementation PawShelter {
	dispatch_source_t _watch;
	NSString *_folder, *_last;
	NSInteger _count;
	NSNumber *_who;
	NSNumber *_buying;
	NSDictionary<NSString *, SKProduct *> *_goods;
	NSMutableDictionary<NSString *, SKPaymentTransaction *> *_open;
	ASWebAuthenticationSession *_web;
	SKProductsRequest *_list;
	NSNumber *_listWho;
}
static PawShelter *me;

+ (void)load {
	me = [PawShelter new];
	[me begin];
}

- (void)begin {
	_open = [NSMutableDictionary new];
	_folder = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
	int fd = open(_folder.fileSystemRepresentation, O_EVTONLY);
	if (fd < 0) return;
	_watch = dispatch_source_create(DISPATCH_SOURCE_TYPE_VNODE, fd, DISPATCH_VNODE_WRITE, dispatch_get_main_queue());
	dispatch_source_set_event_handler(_watch, ^{ [me read]; });
	dispatch_resume(_watch);
}

- (void)read {
	NSString *file = [_folder stringByAppendingPathComponent:@"ask.json"];
	NSData *data = [NSData dataWithContentsOfFile:file];
	NSDictionary *ask = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
	if (![ask isKindOfClass:NSDictionary.class]) return;
	[NSFileManager.defaultManager removeItemAtPath:file error:nil];
	NSString *what = [ask[@"do"] description];
	NSNumber *who = ask[@"id"];
	if ([what isEqualToString:@"apple"]) [self apple:who];
	else if ([what isEqualToString:@"google"]) [self google:who client:[ask[@"client"] description]];
	else if ([what isEqualToString:@"prices"]) [self prices:who skus:ask[@"skus"]];
	else if ([what isEqualToString:@"buy"]) [self buy:who sku:[ask[@"sku"] description]];
	else if ([what isEqualToString:@"done"]) [self done:[ask[@"key"] description]];
	else if ([what isEqualToString:@"film"]) [PawAds.one show:[ask[@"unit"] description] user:[ask[@"user"] description] ticket:[ask[@"ticket"] description] answer:^(NSString *code) { [me answer:who with:@{ @"code" : code }]; }];
	else if ([what isEqualToString:@"identity"] || [what isEqualToString:@"set_identity"] || [what isEqualToString:@"forget_identity"]) [self identity:ask];
}

// Guest credentials are kept in this device's Keychain, never in the saved game.
- (void)identity:(NSDictionary *)ask {
	NSString *profile = ask[@"profile"];
	if (![profile isKindOfClass:NSString.class] || !profile.length || profile.length > 200) return [self answer:ask[@"id"] with:@{@"code":@"NO"}];
	NSDictionary *query = @{(__bridge id)kSecClass:(__bridge id)kSecClassGenericPassword,
		(__bridge id)kSecAttrService:@"no.potehavn.harbor.identity", (__bridge id)kSecAttrAccount:profile};
	NSString *action=ask[@"do"];
	if ([action isEqualToString:@"forget_identity"]) {
		OSStatus status=SecItemDelete((__bridge CFDictionaryRef)query);
		return [self answer:ask[@"id"] with:@{@"code":(status==errSecSuccess || status==errSecItemNotFound)?@"OK":@"NO"}];
	}
	NSMutableDictionary *find=[query mutableCopy];
	find[(__bridge id)kSecReturnData]=@YES;
	CFTypeRef result=NULL;
	OSStatus status=SecItemCopyMatching((__bridge CFDictionaryRef)find,&result);
	NSData *stored=CFBridgingRelease(result);
	NSString *key=stored?[[NSString alloc] initWithData:stored encoding:NSUTF8StringEncoding]:nil;
	if (![action isEqualToString:@"set_identity"] && key.length) return [self answer:ask[@"id"] with:@{@"key":key}];
	if (status!=errSecSuccess && status!=errSecItemNotFound) return [self answer:ask[@"id"] with:@{@"code":@"NO"}];
	key=[action isEqualToString:@"set_identity"]?ask[@"key"]:ask[@"legacy"];
	if (![key isKindOfClass:NSString.class] || !key.length) {
		NSMutableData *random=[NSMutableData dataWithLength:32];
		if (SecRandomCopyBytes(kSecRandomDefault,32,random.mutableBytes)!=errSecSuccess) return [self answer:ask[@"id"] with:@{@"code":@"NO"}];
		key=[random base64EncodedStringWithOptions:0];
	}
	NSDictionary *value=@{(__bridge id)kSecValueData:[key dataUsingEncoding:NSUTF8StringEncoding],
		(__bridge id)kSecAttrAccessible:(__bridge id)kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly};
	if (status==errSecSuccess) status=SecItemUpdate((__bridge CFDictionaryRef)query,(__bridge CFDictionaryRef)value);
	else {
		NSMutableDictionary *add=[query mutableCopy]; [add addEntriesFromDictionary:value];
		status=SecItemAdd((__bridge CFDictionaryRef)add,NULL);
	}
	[self answer:ask[@"id"] with:status==errSecSuccess?@{@"code":@"OK",@"key":key}:@{@"code":@"NO"}];
}

- (void)answer:(NSNumber *)who with:(NSDictionary *)more {
	NSMutableDictionary *out = [more mutableCopy];
	out[@"id"] = who ?: @0;
	NSData *data = [NSJSONSerialization dataWithJSONObject:out options:0 error:nil];
	NSString *name = [NSString stringWithFormat:@"answer-%.0f-%ld.json", NSDate.date.timeIntervalSince1970, (long)++_count];
	[data writeToFile:[_folder stringByAppendingPathComponent:name] options:NSDataWritingAtomic | NSDataWritingFileProtectionCompleteUntilFirstUserAuthentication error:nil];
}

- (UIWindow *)window {
	for (UIScene *scene in UIApplication.sharedApplication.connectedScenes)
		if ([scene isKindOfClass:UIWindowScene.class])
			for (UIWindow *w in ((UIWindowScene *)scene).windows)
				if (w.isKeyWindow) return w;
	return UIApplication.sharedApplication.windows.firstObject;
}

// Apple

- (void)apple:(NSNumber *)who {
	_who = who;
	ASAuthorizationAppleIDRequest *ask = [[ASAuthorizationAppleIDProvider new] createRequest];
	ask.requestedScopes = @[];
	ASAuthorizationController *c = [[ASAuthorizationController alloc] initWithAuthorizationRequests:@[ ask ]];
	c.delegate = self;
	c.presentationContextProvider = self;
	[c performRequests];
}

- (ASPresentationAnchor)presentationAnchorForAuthorizationController:(ASAuthorizationController *)c {
	return [self window];
}

- (void)authorizationController:(ASAuthorizationController *)c didCompleteWithAuthorization:(ASAuthorization *)got {
	NSString *proof = @"";
	if ([got.credential isKindOfClass:ASAuthorizationAppleIDCredential.class]) {
		NSData *token = ((ASAuthorizationAppleIDCredential *)got.credential).identityToken;
		if (token) proof = [[NSString alloc] initWithData:token encoding:NSUTF8StringEncoding] ?: @"";
	}
	[self answer:_who with:@{ @"proof" : proof }];
}

- (void)authorizationController:(ASAuthorizationController *)c didCompleteWithError:(NSError *)why {
	[self answer:_who with:@{ @"proof" : @"", @"why" : @(why.code) }];
}

// Google: its own page in Apple's secure sign-in sheet, with a one-time secret that never leaves the phone.

static NSString *plain(NSData *data) {
	NSString *s = [data base64EncodedStringWithOptions:0];
	s = [[s stringByReplacingOccurrencesOfString:@"+" withString:@"-"] stringByReplacingOccurrencesOfString:@"/" withString:@"_"];
	return [s stringByReplacingOccurrencesOfString:@"=" withString:@""];
}

static NSString *dice(void) {
	NSMutableData *data = [NSMutableData dataWithLength:32];
	if (SecRandomCopyBytes(kSecRandomDefault, 32, data.mutableBytes) != errSecSuccess) return nil;
	return plain(data);
}

- (ASPresentationAnchor)presentationAnchorForWebAuthenticationSession:(ASWebAuthenticationSession *)s {
	return [self window];
}

- (void)google:(NSNumber *)who client:(NSString *)client {
	NSString *secret = dice(), *state = dice();
	NSString *tail = @".apps.googleusercontent.com";
	if (!secret || !state || ![client hasSuffix:tail]) return [self answer:who with:@{ @"proof" : @"" }];
	NSString *scheme = [@"com.googleusercontent.apps." stringByAppendingString:[client substringToIndex:client.length - tail.length]];
	NSString *back = [scheme stringByAppendingString:@":/signed-in"];
	unsigned char sum[CC_SHA256_DIGEST_LENGTH];
	NSData *raw = [secret dataUsingEncoding:NSASCIIStringEncoding];
	CC_SHA256(raw.bytes, (CC_LONG)raw.length, sum);
	NSURLComponents *page = [NSURLComponents componentsWithString:@"https://accounts.google.com/o/oauth2/v2/auth"];
	page.queryItems = @[
		[NSURLQueryItem queryItemWithName:@"client_id" value:client],
		[NSURLQueryItem queryItemWithName:@"redirect_uri" value:back],
		[NSURLQueryItem queryItemWithName:@"response_type" value:@"code"],
		[NSURLQueryItem queryItemWithName:@"scope" value:@"openid"],
		[NSURLQueryItem queryItemWithName:@"state" value:state],
		[NSURLQueryItem queryItemWithName:@"code_challenge" value:plain([NSData dataWithBytes:sum length:sizeof sum])],
		[NSURLQueryItem queryItemWithName:@"code_challenge_method" value:@"S256"],
	];
	_web = [[ASWebAuthenticationSession alloc] initWithURL:page.URL callbackURLScheme:scheme completionHandler:^(NSURL *url, NSError *why) {
		NSString *code = nil, *same = nil;
		for (NSURLQueryItem *q in [NSURLComponents componentsWithURL:url ?: [NSURL URLWithString:@"x:"] resolvingAgainstBaseURL:NO].queryItems) {
			if ([q.name isEqualToString:@"code"]) code = q.value;
			if ([q.name isEqualToString:@"state"]) same = q.value;
		}
		if (!code || ![same isEqualToString:state]) return [me answer:who with:@{ @"proof" : @"" }];
		NSMutableURLRequest *ask = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:@"https://oauth2.googleapis.com/token"]];
		NSURLComponents *form = [NSURLComponents new];
		form.queryItems = @[
			[NSURLQueryItem queryItemWithName:@"client_id" value:client],
			[NSURLQueryItem queryItemWithName:@"code" value:code],
			[NSURLQueryItem queryItemWithName:@"code_verifier" value:secret],
			[NSURLQueryItem queryItemWithName:@"grant_type" value:@"authorization_code"],
			[NSURLQueryItem queryItemWithName:@"redirect_uri" value:back],
		];
		ask.HTTPMethod = @"POST";
		ask.HTTPBody = [[form.percentEncodedQuery stringByReplacingOccurrencesOfString:@"+" withString:@"%2B"] dataUsingEncoding:NSUTF8StringEncoding];
		[ask setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
		[[NSURLSession.sharedSession dataTaskWithRequest:ask completionHandler:^(NSData *data, NSURLResponse *r, NSError *e) {
			NSDictionary *got = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
			NSString *proof = [got isKindOfClass:NSDictionary.class] ? got[@"id_token"] : nil;
			dispatch_async(dispatch_get_main_queue(), ^{ [me answer:who with:@{ @"proof" : proof ?: @"" }]; });
		}] resume];
	}];
	_web.presentationContextProvider = self;
	if (![_web start]) [self answer:who with:@{ @"proof" : @"" }];
}

// The shop

- (void)prices:(NSNumber *)who skus:(NSArray *)skus {
	// From here on Apple may also hand over purchases that were interrupted earlier.
	static dispatch_once_t once;
	dispatch_once(&once, ^{ [SKPaymentQueue.defaultQueue addTransactionObserver:me]; });
	_listWho = who;
	_list = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithArray:skus ?: @[]]];
	_list.delegate = self;
	[_list start];
}

- (void)productsRequest:(SKProductsRequest *)r didReceiveResponse:(SKProductsResponse *)got {
	NSMutableDictionary *goods = [NSMutableDictionary new], *prices = [NSMutableDictionary new];
	for (SKProduct *p in got.products) {
		NSNumberFormatter *f = [NSNumberFormatter new];
		f.numberStyle = NSNumberFormatterCurrencyStyle;
		f.locale = p.priceLocale;
		goods[p.productIdentifier] = p;
		prices[p.productIdentifier] = [f stringFromNumber:p.price] ?: @"";
	}
	dispatch_async(dispatch_get_main_queue(), ^{
		self->_goods = goods;
		[self answer:self->_listWho with:@{ @"prices" : prices }];
	});
}

- (void)request:(SKRequest *)r didFailWithError:(NSError *)why {
	dispatch_async(dispatch_get_main_queue(), ^{ [self answer:self->_listWho with:@{ @"prices" : @{} }]; });
}

- (void)buy:(NSNumber *)who sku:(NSString *)sku {
	SKProduct *p = _goods[sku];
	if (!p || !SKPaymentQueue.canMakePayments) return [self answer:who with:@{ @"code" : @"SETUP" }];
	_buying = who;
	[SKPaymentQueue.defaultQueue addPayment:[SKPayment paymentWithProduct:p]];
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)deals {
	dispatch_async(dispatch_get_main_queue(), ^{
		for (SKPaymentTransaction *deal in deals) {
			if (deal.transactionState == SKPaymentTransactionStatePurchased) {
				NSData *paper = [NSData dataWithContentsOfURL:NSBundle.mainBundle.appStoreReceiptURL];
				NSString *key = deal.transactionIdentifier ?: @"";
				self->_open[key] = deal;
				[self answer:self->_buying with:@{ @"code" : @"PAID", @"key" : key, @"receipt" : [paper base64EncodedStringWithOptions:0] ?: @"" }];
				self->_buying = nil;
			} else if (deal.transactionState == SKPaymentTransactionStateFailed) {
				[self answer:self->_buying with:@{ @"code" : @"NO", @"why" : @(deal.error.code) }];
				self->_buying = nil;
				[queue finishTransaction:deal];
			} else if (deal.transactionState == SKPaymentTransactionStateDeferred) {
				// A parent has to say yes first. The purchase comes back later by itself.
				[self answer:self->_buying with:@{ @"code" : @"LATER" }];
				self->_buying = nil;
			}
		}
	});
}

// The server has put the diamonds in place. Until then the App Store keeps offering the purchase again.
- (void)done:(NSString *)key {
	SKPaymentTransaction *deal = _open[key];
	if (deal) [SKPaymentQueue.defaultQueue finishTransaction:deal];
	[_open removeObjectForKey:key];
}
@end
