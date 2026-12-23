package no.potehavn.harbor;

import android.app.Activity;

import androidx.annotation.NonNull;

import com.google.android.gms.ads.AdError;
import com.google.android.gms.ads.AdRequest;
import com.google.android.gms.ads.AgeRestrictedTreatment;
import com.google.android.gms.ads.FullScreenContentCallback;
import com.google.android.gms.ads.LoadAdError;
import com.google.android.gms.ads.MobileAds;
import com.google.android.gms.ads.RequestConfiguration;
import com.google.android.gms.ads.rewarded.RewardedAd;
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback;
import com.google.android.gms.ads.rewarded.ServerSideVerificationOptions;
import com.google.android.ump.ConsentInformation;
import com.google.android.ump.ConsentRequestParameters;
import com.google.android.ump.UserMessagingPlatform;

/** Films the player asks for. Google's code stays asleep until the first one. Children play this and nobody is asked
 * for an age, so every player gets the ads made for children: never personal, and rated for everyone. */
class Ads {
	interface Answer {
		void say(String code);
	}

	private static final String PRACTICE = "ca-app-pub-3940256099942544/";
	private static boolean awake;

	/** Google's consent tool is told that the player may be a child. Then it never asks, because a child cannot say yes. */
	private static void rules(Activity a, Runnable then) {
		ConsentInformation info = UserMessagingPlatform.getConsentInformation(a);
		info.requestConsentInfoUpdate(a, new ConsentRequestParameters.Builder().setTagForUnderAgeOfConsent(true).build(),
			then::run, error -> then.run());
	}

	/** SEEN: watched to the end. NO: closed early. NONE: no film to show just now. */
	static void show(Activity a, String unit, String user, String ticket, Answer answer) {
		rules(a, () -> {
			if (!UserMessagingPlatform.getConsentInformation(a).canRequestAds() && !unit.startsWith(PRACTICE)) {
				answer.say("NONE");
				return;
			}
			if (!awake) {
				awake = true;
				MobileAds.setRequestConfiguration(new RequestConfiguration.Builder()
					.setAgeRestrictedTreatment(AgeRestrictedTreatment.CHILD)
					.setMaxAdContentRating(RequestConfiguration.MAX_AD_CONTENT_RATING_G).build());
				MobileAds.initialize(a.getApplicationContext());
			}
			RewardedAd.load(a, unit, new AdRequest.Builder().build(), new RewardedAdLoadCallback() {
				@Override
				public void onAdFailedToLoad(@NonNull LoadAdError why) {
					answer.say("NONE");
				}

				@Override
				public void onAdLoaded(@NonNull RewardedAd film) {
					boolean[] seen = {false};
					film.setServerSideVerificationOptions(new ServerSideVerificationOptions.Builder()
						.setUserId(user).setCustomData(ticket).build());
					film.setFullScreenContentCallback(new FullScreenContentCallback() {
						@Override
						public void onAdDismissedFullScreenContent() {
							answer.say(seen[0] ? "SEEN" : "NO");
						}

						@Override
						public void onAdFailedToShowFullScreenContent(@NonNull AdError why) {
							answer.say("NONE");
						}
					});
					film.show(a, reward -> seen[0] = true);
				}
			});
		});
	}
}
