// Films the player asks for, for iPhone and iPad. Google's code stays asleep until the first one. Children play this and
// nobody is asked for an age, so every player gets the ads made for children: never personal, and rated for everyone.
// The game does not ask to follow anyone across other apps.
@import Foundation;
@import GoogleMobileAds;
@import UIKit;
@import UserMessagingPlatform;

@interface PawAds : NSObject <GADFullScreenContentDelegate>
@end

static NSString *const practice = @"ca-app-pub-3940256099942544/";

@implementation PawAds {
	GADRewardedAd *_film;
	BOOL _seen, _awake;
	void (^_answer)(NSString *);
}

+ (PawAds *)one {
	static PawAds *it;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ it = [PawAds new]; });
	return it;
}

- (UIViewController *)top {
	for (UIScene *scene in UIApplication.sharedApplication.connectedScenes)
		if ([scene isKindOfClass:UIWindowScene.class])
			for (UIWindow *w in ((UIWindowScene *)scene).windows)
				if (w.isKeyWindow && w.rootViewController) return w.rootViewController;
	return UIApplication.sharedApplication.delegate.window.rootViewController;
}

- (void)say:(NSString *)code {
	void (^answer)(NSString *) = _answer;
	_answer = nil;
	_film = nil;
	if (answer) answer(code);
}

// SEEN: watched to the end. NO: closed early. NONE: no film to show just now.
- (void)show:(NSString *)unit user:(NSString *)user ticket:(NSString *)ticket answer:(void (^)(NSString *))answer {
	if (_answer) return answer(@"NONE");
	_answer = [answer copy];
	_seen = NO;
	// Google's consent tool is told that the player may be a child. Then it never asks, because a child cannot say yes.
	UMPRequestParameters *rules = [UMPRequestParameters new];
	rules.tagForUnderAgeOfConsent = YES;
	[UMPConsentInformation.sharedInstance requestConsentInfoUpdateWithParameters:rules completionHandler:^(NSError *error) {
		[self load:unit user:user ticket:ticket];
	}];
}

- (void)load:(NSString *)unit user:(NSString *)user ticket:(NSString *)ticket {
	if (!UMPConsentInformation.sharedInstance.canRequestAds && ![unit hasPrefix:practice]) return [self say:@"NONE"];
	if (!_awake) {
		_awake = YES;
		GADMobileAds.sharedInstance.requestConfiguration.ageRestrictedTreatment = GADAgeRestrictedTreatmentChild;
		GADMobileAds.sharedInstance.requestConfiguration.maxAdContentRating = GADMaxAdContentRatingGeneral;
		[GADMobileAds.sharedInstance startWithCompletionHandler:nil];
	}
	[GADRewardedAd loadWithAdUnitID:unit request:[GADRequest request] completionHandler:^(GADRewardedAd *film, NSError *error) {
		dispatch_async(dispatch_get_main_queue(), ^{
			if (!film) return [self say:@"NONE"];
			GADServerSideVerificationOptions *mark = [GADServerSideVerificationOptions new];
			mark.userIdentifier = user;
			mark.customRewardString = ticket;
			film.serverSideVerificationOptions = mark;
			film.fullScreenContentDelegate = self;
			self->_film = film;
			[film presentFromRootViewController:[self top] userDidEarnRewardHandler:^{ self->_seen = YES; }];
		});
	}];
}

- (void)adDidDismissFullScreenContent:(id<GADFullScreenPresentingAd>)ad {
	[self say:_seen ? @"SEEN" : @"NO"];
}

- (void)ad:(id<GADFullScreenPresentingAd>)ad didFailToPresentFullScreenContentWithError:(NSError *)error {
	[self say:@"NONE"];
}
@end
