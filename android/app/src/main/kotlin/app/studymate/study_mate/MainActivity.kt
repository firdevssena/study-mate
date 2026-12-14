package app.studymate.study_mate

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Strict mode helpers: when the screen last turned off (locking the phone is
 * not leaving the app), and pinning the app while a strict session runs.
 */
class MainActivity : FlutterActivity() {
    private var screenOffAt = 0L
    private val screenOff = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == Intent.ACTION_SCREEN_OFF) screenOffAt = System.currentTimeMillis()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val filter = IntentFilter(Intent.ACTION_SCREEN_OFF)
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(screenOff, filter, Context.RECEIVER_EXPORTED)
        } else {
            registerReceiver(screenOff, filter)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "study_mate/surfaces")
            .setMethodCallHandler { call, result ->
                if (call.method == "sharedDir") {
                    result.success(filesDir.absolutePath)
                } else if (call.method == "update") {
                    (call.arguments as? String)?.let {
                        FocusWidgetProvider.update(this, it)
                        FocusNotification.update(this, it)
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "study_mate/strict")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "lastLockAt" -> result.success(screenOffAt)
                    "isScreenOn" -> result.success(
                        (getSystemService(Context.POWER_SERVICE) as PowerManager).isInteractive,
                    )
                    "pin" -> result.success(
                        try {
                            startLockTask(); true
                        } catch (e: Exception) {
                            false
                        },
                    )
                    "unpin" -> {
                        try {
                            stopLockTask()
                        } catch (_: Exception) {
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        try {
            unregisterReceiver(screenOff)
        } catch (_: Exception) {
        }
        super.onDestroy()
    }
}
