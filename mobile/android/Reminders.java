package no.potehavn.harbor;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.BitmapFactory;
import android.os.Build;
import java.util.Calendar;
import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

/**
 * Friendly notes while the player is away. The game makes the plan and this keeps it, also when the phone is restarted.
 * One alarm at a time, and a new note takes the place of the old one. No server, no tracking.
 */
public class Reminders extends BroadcastReceiver {
	private static final int FLAGS = PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE;
	private static final String CHANNEL = "notes", RING = "no.potehavn.harbor.NOTE";
	private static final int TEAL = 0xff0b6b75;

	/** A list of {at, title, text}, earliest first, at in seconds since 1970. An empty list takes away everything. */
	public static void plan(Context context, String notes, String name) {
		kept(context).edit().putString("notes", notes).putString("name", name).commit();
		board(context).cancel(1);
		arm(context);
	}

	/** Whether the phone lets the notes through. */
	public static boolean allowed(Context context) {
		return board(context).areNotificationsEnabled();
	}

	@Override
	public void onReceive(Context context, Intent intent) {
		if (RING.equals(intent.getAction())) {
			// The phone may be late. Then it is better to wait for the morning than to ring at night.
			Calendar clock = Calendar.getInstance();
			int hour = clock.get(Calendar.HOUR_OF_DAY);
			if (hour < 9 || hour >= 21) {
				if (hour >= 21) clock.add(Calendar.DATE, 1);
				clock.set(Calendar.HOUR_OF_DAY, 9);
				clock.set(Calendar.MINUTE, 0);
				ring(context, clock.getTimeInMillis());
				return;
			}
			show(context);
		}
		// After a restart or an update the phone has forgotten the alarm.
		arm(context);
	}

	private static void arm(Context context) {
		long now = System.currentTimeMillis() / 1000;
		JSONArray notes = notes(context);
		for (int i = 0; i < notes.length(); i++) {
			long at = notes.optJSONObject(i).optLong("at");
			if (at > now) {
				ring(context, at * 1000);
				return;
			}
		}
		alarms(context).cancel(job(context));
	}

	private static void ring(Context context, long at) {
		alarms(context).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, job(context));
	}

	private static void show(Context context) {
		long now = System.currentTimeMillis() / 1000;
		JSONObject due = null;
		JSONArray notes = notes(context);
		for (int i = 0; i < notes.length(); i++) {
			JSONObject note = notes.optJSONObject(i);
			long at = note.optLong("at");
			if (at <= now && at > now - 18 * 3600) due = note;
		}
		NotificationManager board = board(context);
		if (due == null || !board.areNotificationsEnabled()) return;
		Notification.Builder note;
		if (Build.VERSION.SDK_INT >= 26) {
			// The first version had a silent channel. A channel cannot be changed, only replaced.
			board.deleteNotificationChannel("paw");
			board.createNotificationChannel(new NotificationChannel(CHANNEL, kept(context).getString("name", "Paw Rescue"), NotificationManager.IMPORTANCE_DEFAULT));
			note = new Notification.Builder(context, CHANNEL);
		} else note = new Notification.Builder(context).setDefaults(Notification.DEFAULT_SOUND);
		Intent open = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
		// The heart with the paw from the logo in the status bar, Tilly beside the text.
		int heart = picture(context, "paw_note"), tilly = picture(context, "paw_tilly");
		if (tilly != 0) note.setLargeIcon(BitmapFactory.decodeResource(context.getResources(), tilly));
		board.notify(1, note.setSmallIcon(heart != 0 ? heart : context.getApplicationInfo().icon)
			.setColor(TEAL)
			.setContentTitle(due.optString("title"))
			.setContentText(due.optString("text"))
			.setStyle(new Notification.BigTextStyle().bigText(due.optString("text")))
			.setAutoCancel(true)
			.setContentIntent(PendingIntent.getActivity(context, 2, open, FLAGS))
			.build());
	}

	private static int picture(Context context, String name) {
		return context.getResources().getIdentifier(name, "drawable", context.getPackageName());
	}

	private static PendingIntent job(Context context) {
		return PendingIntent.getBroadcast(context, 1, new Intent(context, Reminders.class).setAction(RING), FLAGS);
	}

	private static JSONArray notes(Context context) {
		try {
			return new JSONArray(kept(context).getString("notes", "[]"));
		} catch (JSONException e) {
			return new JSONArray();
		}
	}

	private static SharedPreferences kept(Context context) {
		return context.getSharedPreferences("notes", Context.MODE_PRIVATE);
	}

	private static NotificationManager board(Context context) {
		return (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
	}

	private static AlarmManager alarms(Context context) {
		return (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
	}
}
