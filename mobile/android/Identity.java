package no.potehavn.harbor;

import android.app.Activity;
import android.content.SharedPreferences;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import org.json.JSONObject;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.security.SecureRandom;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/** Encrypt guest credentials with an Android Keystore key, without a library or backup copy. */
final class Identity {
    private static final String ALIAS = "paw-rescue-identity-v1";
    static JSONObject run(Activity activity, JSONObject ask) throws Exception {
        String profile=ask.getString("profile"), action=ask.getString("do");
        if (profile.isEmpty() || profile.length()>200) throw new IllegalArgumentException("profile");
        SharedPreferences prefs=activity.getSharedPreferences("paw-identity",0);
        if (action.equals("forget_identity")) return new JSONObject().put("code",prefs.edit().remove(profile).commit()?"OK":"NO");
        KeyStore store=KeyStore.getInstance("AndroidKeyStore"); store.load(null);
        if (!store.containsAlias(ALIAS)) {
            KeyGenerator gen=KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES,"AndroidKeyStore");
            gen.init(new KeyGenParameterSpec.Builder(ALIAS,KeyProperties.PURPOSE_ENCRYPT|KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build());
            gen.generateKey();
        }
        SecretKey key=(SecretKey)store.getKey(ALIAS,null);
        String saved=prefs.getString(profile,null), value=null;
        if (!action.equals("set_identity") && saved!=null) {
            String[] parts=saved.split(":");
            Cipher cipher=Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE,key,new GCMParameterSpec(128,Base64.decode(parts[0],Base64.NO_WRAP)));
            cipher.updateAAD(profile.getBytes(StandardCharsets.UTF_8));
            value=new String(cipher.doFinal(Base64.decode(parts[1],Base64.NO_WRAP)),StandardCharsets.UTF_8);
        } else {
            value=ask.optString(action.equals("set_identity")?"key":"legacy","");
            if (value.isEmpty()) {byte[] random=new byte[32];new SecureRandom().nextBytes(random);value=Base64.encodeToString(random,Base64.NO_WRAP);}
            Cipher cipher=Cipher.getInstance("AES/GCM/NoPadding");cipher.init(Cipher.ENCRYPT_MODE,key);
            cipher.updateAAD(profile.getBytes(StandardCharsets.UTF_8));
            String encrypted=Base64.encodeToString(cipher.getIV(),Base64.NO_WRAP)+":"+Base64.encodeToString(cipher.doFinal(value.getBytes(StandardCharsets.UTF_8)),Base64.NO_WRAP);
            if (!prefs.edit().putString(profile,encrypted).commit()) throw new IllegalStateException("save");
        }
        return new JSONObject().put("code","OK").put("key",value);
    }
}
