package app.studymate.study_mate

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * Home screen widget: up to four friends and what they are doing now
 * (studying in a room, focusing, online, away). It shows what the app
 * last sent (FocusWidgetProvider stores it), so it is as fresh as the
 * app's last look at the friends list.
 */
class FriendsWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    companion object {
        private val ROWS = listOf(
            Triple(R.id.friend_row_0, R.id.friend_dot_0, Pair(R.id.friend_name_0, R.id.friend_status_0)),
            Triple(R.id.friend_row_1, R.id.friend_dot_1, Pair(R.id.friend_name_1, R.id.friend_status_1)),
            Triple(R.id.friend_row_2, R.id.friend_dot_2, Pair(R.id.friend_name_2, R.id.friend_status_2)),
            Triple(R.id.friend_row_3, R.id.friend_dot_3, Pair(R.id.friend_name_3, R.id.friend_status_3)),
        )

        private val FACES = listOf(R.id.friend_face_0, R.id.friend_face_1, R.id.friend_face_2, R.id.friend_face_3)

        /** Redraws every friends widget from the stored data. */
        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, FriendsWidgetProvider::class.java))
            for (id in ids) manager.updateAppWidget(id, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val v = RemoteViews(context.packageName, R.layout.friends_widget)
            val d = FocusWidgetProvider.stored(context)
            v.setTextViewText(R.id.friends_title, d.optString("friendsTitle", "Focus: Study Mate"))
            val friends = d.optJSONArray("friends")
            val n = friends?.length() ?: 0
            v.setViewVisibility(R.id.friends_empty, if (n == 0) View.VISIBLE else View.GONE)
            v.setTextViewText(R.id.friends_empty, d.optString("friendsEmpty", ""))
            ROWS.forEachIndexed { i, (row, dot, text) ->
                val f: JSONObject? = if (i < n) friends!!.optJSONObject(i) else null
                if (f == null) {
                    v.setViewVisibility(row, View.GONE)
                    return@forEachIndexed
                }
                v.setViewVisibility(row, View.VISIBLE)
                v.setTextViewText(text.first, f.optString("name"))
                val face = FACES[i]
                val bmp = f.optString("avatar").takeIf { it.isNotEmpty() }?.let {
                    try { BitmapFactory.decodeFile(it) } catch (_: Exception) { null }
                }
                if (bmp != null) {
                    v.setImageViewBitmap(face, bmp)
                    v.setViewVisibility(face, View.VISIBLE)
                } else {
                    v.setViewVisibility(face, View.GONE)
                }
                v.setTextViewText(text.second, f.optString("status"))
                v.setTextColor(dot, when (f.optString("state")) {
                    "focusing", "inRoom" -> Color.parseColor("#FFC24D")
                    "online" -> Color.parseColor("#5FD38A")
                    else -> Color.parseColor("#7C89A8")
                })
            }
            val open = PendingIntent.getActivity(
                context, 1, Intent(context, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            v.setOnClickPendingIntent(R.id.friends_root, open)
            return v
        }
    }
}
