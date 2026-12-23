package no.potehavn.harbor;

import android.app.Activity;
import android.os.CancellationSignal;

import androidx.annotation.NonNull;
import androidx.credentials.Credential;
import androidx.credentials.CredentialManager;
import androidx.credentials.CredentialManagerCallback;
import androidx.credentials.GetCredentialRequest;
import androidx.credentials.GetCredentialResponse;
import androidx.credentials.exceptions.GetCredentialException;

import com.android.billingclient.api.BillingClient;
import com.android.billingclient.api.BillingClient.BillingResponseCode;
import com.android.billingclient.api.BillingClient.ProductType;
import com.android.billingclient.api.BillingClientStateListener;
import com.android.billingclient.api.BillingFlowParams;
import com.android.billingclient.api.BillingResult;
import com.android.billingclient.api.ConsumeParams;
import com.android.billingclient.api.PendingPurchasesParams;
import com.android.billingclient.api.ProductDetails;
import com.android.billingclient.api.Purchase;
import com.android.billingclient.api.QueryProductDetailsParams;
import com.android.billingclient.api.QueryPurchasesParams;
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption;
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentLinkedQueue;

/** Sign-in and the diamond shop. The game asks with one line of JSON and fetches the answers when it is ready. */
public class Shelter {
	private static final ConcurrentLinkedQueue<String> answers = new ConcurrentLinkedQueue<>();
	private static final Map<String, ProductDetails> goods = new HashMap<>();
	private static BillingClient shop;
	private static int buying;

	/** The next answer, or an empty text. */
	public static String next() {
		String a = answers.poll();
		return a == null ? "" : a;
	}

	public static void ask(Activity activity, String text) {
		activity.runOnUiThread(() -> {
			int id = 0;
			try {
				JSONObject ask = new JSONObject(text);
				id = ask.getInt("id");
				switch (ask.getString("do")) {
					case "identity": case "set_identity": case "forget_identity":
						try { JSONObject got=Identity.run(activity,ask); got.put("id",id); answers.add(got.toString()); }
						catch (Exception error) { say(id,"code","NO"); }
						break;
					case "google": google(activity, id, ask.getString("client")); break;
					case "prices": prices(activity, id, ask.getJSONArray("skus")); break;
					case "buy": buy(activity, id, ask.getString("sku")); break;
					case "done": done(ask.getString("key")); break;
					case "film": { int who = id; Ads.show(activity, ask.getString("unit"), ask.getString("user"), ask.getString("ticket"), code -> say(who, "code", code)); break; }
					default: say(id, "code", "SETUP");
				}
			} catch (JSONException | RuntimeException why) {
				say(id, "code", "NO", "proof", "", "why", String.valueOf(why.getMessage()));
			}
		});
	}

	private static void say(int id, Object... pairs) {
		try {
			JSONObject out = new JSONObject().put("id", id);
			for (int i = 0; i < pairs.length; i += 2) out.put((String) pairs[i], pairs[i + 1]);
			answers.add(out.toString());
		} catch (JSONException ignored) {
		}
	}

	private static void google(Activity activity, int id, String client) {
		GetCredentialRequest ask = new GetCredentialRequest.Builder()
			.addCredentialOption(new GetSignInWithGoogleOption.Builder(client).build()).build();
		CredentialManager.create(activity).getCredentialAsync(activity, ask, new CancellationSignal(), activity.getMainExecutor(),
			new CredentialManagerCallback<GetCredentialResponse, GetCredentialException>() {
				@Override
				public void onResult(GetCredentialResponse got) {
					Credential c = got.getCredential();
					boolean right = GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL.equals(c.getType());
					say(id, "proof", right ? GoogleIdTokenCredential.createFrom(c.getData()).getIdToken() : "");
				}

				@Override
				public void onError(@NonNull GetCredentialException why) {
					say(id, "proof", "", "why", why.getType());
				}
			});
	}

	private static void prices(Activity activity, int id, JSONArray skus) throws JSONException {
		List<QueryProductDetailsParams.Product> list = new ArrayList<>();
		for (int i = 0; i < skus.length(); i++)
			list.add(QueryProductDetailsParams.Product.newBuilder().setProductId(skus.getString(i)).setProductType(ProductType.INAPP).build());
		if (shop == null)
			shop = BillingClient.newBuilder(activity.getApplicationContext())
				.enablePendingPurchases(PendingPurchasesParams.newBuilder().enableOneTimeProducts().build())
				.enableAutoServiceReconnection()
				.setListener(Shelter::sold).build();
		if (shop.isReady()) {
			look(id, list);
			return;
		}
		shop.startConnection(new BillingClientStateListener() {
			private boolean said;

			@Override
			public void onBillingSetupFinished(@NonNull BillingResult r) {
				if (said) return;
				said = true;
				if (r.getResponseCode() == BillingResponseCode.OK) look(id, list);
				else say(id, "prices", new JSONObject());
			}

			@Override
			public void onBillingServiceDisconnected() {
			}
		});
	}

	private static void look(int id, List<QueryProductDetailsParams.Product> list) {
		shop.queryProductDetailsAsync(QueryProductDetailsParams.newBuilder().setProductList(list).build(), (r, got) -> {
			JSONObject out = new JSONObject();
			for (ProductDetails p : got.getProductDetailsList()) {
				ProductDetails.OneTimePurchaseOfferDetails o = p.getOneTimePurchaseOfferDetails();
				if (o == null) continue;
				synchronized (goods) {
					goods.put(p.getProductId(), p);
				}
				try {
					out.put(p.getProductId(), o.getFormattedPrice());
				} catch (JSONException ignored) {
				}
			}
			say(id, "prices", out);
		});
		// Purchases that were paid for but interrupted before the diamonds arrived.
		shop.queryPurchasesAsync(QueryPurchasesParams.newBuilder().setProductType(ProductType.INAPP).build(), (r, old) -> {
			for (Purchase p : old) hand(0, p);
		});
	}

	private static void buy(Activity activity, int id, String sku) {
		ProductDetails p;
		synchronized (goods) {
			p = goods.get(sku);
		}
		if (shop == null || p == null) {
			say(id, "code", "SETUP");
			return;
		}
		BillingFlowParams.ProductDetailsParams.Builder one = BillingFlowParams.ProductDetailsParams.newBuilder().setProductDetails(p);
		ProductDetails.OneTimePurchaseOfferDetails offer = p.getOneTimePurchaseOfferDetails();
		if (offer != null && offer.getOfferToken() != null) one.setOfferToken(offer.getOfferToken());
		buying = id;
		BillingResult r = shop.launchBillingFlow(activity, BillingFlowParams.newBuilder().setProductDetailsParamsList(List.of(one.build())).build());
		if (r.getResponseCode() != BillingResponseCode.OK) {
			buying = 0;
			say(id, "code", "NO", "why", r.getDebugMessage());
		}
	}

	private static void sold(BillingResult r, List<Purchase> list) {
		int id = buying;
		buying = 0;
		if (r.getResponseCode() == BillingResponseCode.OK && list != null) {
			for (Purchase p : list) hand(id, p);
		} else say(id, "code", "NO", "why", r.getDebugMessage());
	}

	private static void hand(int id, Purchase p) {
		if (p.getPurchaseState() == Purchase.PurchaseState.PURCHASED)
			say(id, "code", "PAID", "key", p.getPurchaseToken(), "receipt", p.getOriginalJson());
		else if (id != 0) say(id, "code", "LATER");
	}

	/** The server has put the diamonds in place, so the same pack can be bought again. */
	private static void done(String key) {
		if (shop != null) shop.consumeAsync(ConsumeParams.newBuilder().setPurchaseToken(key).build(), (r, token) -> { });
	}
}
