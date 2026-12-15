package app.studymate.study_mate

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/** Home screen widget: today's minutes and streak, or the running timer. */
class FocusWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    companion object {
        private const val PREFS = "study_mate_surfaces"
        private const val KEY = "surfaces"

        /** Stores what the app sent and redraws every widget. */
        fun update(context: Context, json: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, FocusWidgetProvider::class.java))
            for (id in ids) manager.updateAppWidget(id, views(context))
            FriendsWidgetProvider.refresh(context)
        }

        /** What the app last sent (empty before its first run). */
        fun stored(context: Context): JSONObject {
            val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null)
            return try {
                if (json != null) JSONObject(json) else JSONObject()
            } catch (_: Exception) {
                JSONObject()
            }
        }

        private fun views(context: Context): RemoteViews {
            val v = RemoteViews(context.packageName, R.layout.focus_widget)
            val d = stored(context)
            val now = System.currentTimeMillis()
            val endsAt = if (d.isNull("endsAt")) 0L else d.optLong("endsAt")
            val paused = d.optBoolean("paused")
            val running = d.optBoolean("active") && (paused || endsAt > now)

            v.setTextViewText(R.id.widget_title, if (running) d.optString("title") else "Focus: Study Mate")
            v.setTextViewText(R.id.widget_streak, d.optString("streakText"))
            if (running && !paused) {
                v.setViewVisibility(R.id.widget_timer, View.VISIBLE)
                v.setViewVisibility(R.id.widget_big, View.GONE)
                v.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime() + (endsAt - now), null, true)
                v.setChronometerCountDown(R.id.widget_timer, true)
                v.setTextViewText(R.id.widget_caption, "")
            } else {
                v.setChronometer(R.id.widget_timer, SystemClock.elapsedRealtime(), null, false)
                v.setViewVisibility(R.id.widget_timer, View.GONE)
                v.setViewVisibility(R.id.widget_big, View.VISIBLE)
                if (running) {
                    val s = d.optInt("remaining")
                    v.setTextViewText(R.id.widget_big, String.format("%d:%02d", s / 60, s % 60))
                    v.setTextViewText(R.id.widget_caption, d.optString("pausedText"))
                } else {
                    v.setTextViewText(R.id.widget_big, "${d.optInt("todayMinutes")} dk")
                    v.setTextViewText(R.id.widget_caption, d.optString("todayLabel", ""))
                }
            }
            val open = PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            v.setOnClickPendingIntent(R.id.widget_root, open)
            return v
        }
    }
}
