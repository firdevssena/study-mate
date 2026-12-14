package app.studymate.study_mate

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * The ongoing focus notification shown in the shade and on the lock screen:
 * a night-blue card with a big live countdown.
 */
object FocusNotification {
    private const val ID = 77
    private const val CHANNEL = "focus_timer"

    fun update(context: Context, json: String) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val d = try {
            JSONObject(json)
        } catch (_: Exception) {
            return
        }
        val now = System.currentTimeMillis()
        val endsAt = if (d.isNull("endsAt")) 0L else d.optLong("endsAt")
        val paused = d.optBoolean("paused")
        if (!d.optBoolean("active") || (!paused && endsAt <= now)) {
            nm.cancel(ID)
            return
        }
        if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CHANNEL) == null) {
            // Silent ("low") channels are hidden on the lock screen, so this
            // one is default importance, without sound or vibration.
            val ch = NotificationChannel(CHANNEL, "Focus timer", NotificationManager.IMPORTANCE_DEFAULT)
            ch.setSound(null, null)
            ch.enableVibration(false)
            ch.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            nm.createNotificationChannel(ch)
        }

        val small = views(context, d, R.layout.notif_focus, paused, endsAt, now)
        val big = views(context, d, R.layout.notif_focus_big, paused, endsAt, now)
        val open = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val b = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(context, CHANNEL)
        else @Suppress("DEPRECATION") Notification.Builder(context)
        b.setSmallIcon(R.drawable.ic_stat_focus)
            .setColor(0xFF24345F.toInt())
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentTitle(d.optString("title"))
            .setContentIntent(open)
            .setCustomContentView(small)
            .setCustomBigContentView(big)
            .setStyle(Notification.DecoratedCustomViewStyle())
        try {
            nm.notify(ID, b.build())
        } catch (_: SecurityException) {
        }
    }

    private fun views(
        context: Context, d: JSONObject, layout: Int, paused: Boolean, endsAt: Long, now: Long,
    ): RemoteViews {
        val v = RemoteViews(context.packageName, layout)
        v.setTextViewText(R.id.n_title, d.optString("title"))
        v.setTextViewText(
            R.id.n_sub,
            if (paused) d.optString("pausedText") else d.optString("subtitle"),
        )
        if (paused) {
            val s = d.optInt("remaining")
            v.setViewVisibility(R.id.n_timer, View.GONE)
            v.setViewVisibility(R.id.n_static, View.VISIBLE)
            v.setTextViewText(R.id.n_static, String.format("%d:%02d", s / 60, s % 60))
        } else {
            v.setViewVisibility(R.id.n_static, View.GONE)
            v.setViewVisibility(R.id.n_timer, View.VISIBLE)
            v.setChronometer(R.id.n_timer, SystemClock.elapsedRealtime() + (endsAt - now), null, true)
            v.setChronometerCountDown(R.id.n_timer, true)
        }
        return v
    }
}
