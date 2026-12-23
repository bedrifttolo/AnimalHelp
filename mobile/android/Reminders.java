package no.potehavn.harbor;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Build;

/** One friendly local notification at a time. The game decides when; no server, no tracking. */
public class Reminders extends BroadcastReceiver {
	private static final int FLAGS = PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE;

	/** Seconds since 1970 as text; an empty text cancels what was planned. */
	public static void plan(Context context, String title, String text, String at) {
		Intent intent = new Intent(context, Reminders.class).putExtra("title", title).putExtra("text", text);
		PendingIntent job = PendingIntent.getBroadcast(context, 1, intent, FLAGS);
		AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
		alarms.cancel(job);
		if (!text.isEmpty()) alarms.setWindow(AlarmManager.RTC, Long.parseLong(at) * 1000L, 15 * 60 * 1000L, job);
	}

	@Override
	public void onReceive(Context context, Intent intent) {
		NotificationManager board = (NotificationManager) context.getSystemService(Context.NOTIFICATION_SERVICE);
		Notification.Builder note;
		if (Build.VERSION.SDK_INT >= 26) {
			board.createNotificationChannel(new NotificationChannel("paw", "Paw Rescue", NotificationManager.IMPORTANCE_LOW));
			note = new Notification.Builder(context, "paw");
		} else note = new Notification.Builder(context);
		Intent open = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
		board.notify(1, note.setSmallIcon(context.getApplicationInfo().icon)
			.setContentTitle(intent.getStringExtra("title"))
			.setContentText(intent.getStringExtra("text"))
			.setAutoCancel(true)
			.setContentIntent(PendingIntent.getActivity(context, 2, open, FLAGS))
			.build());
	}
}
