package com.vir.medirem

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.text.format.DateFormat
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

/**
 * Listens for Android TIMEZONE_CHANGED and TIME_SET broadcasts (Spec 3.25) so
 * scheduled reminders follow the user's travel policy even before opening the app.
 */
class TimezoneChangedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action != Intent.ACTION_TIMEZONE_CHANGED && action != Intent.ACTION_TIME_CHANGED) {
            return
        }

        val appContext = context.applicationContext
        val pendingResult = goAsync()
        val mainHandler = Handler(Looper.getMainLooper())

        mainHandler.post {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(appContext)
            loader.ensureInitializationComplete(appContext, null)

            val engine = FlutterEngine(appContext)
            GeneratedPluginRegistrant.registerWith(engine)

            var finished = false
            val cleanup = Runnable {
                if (!finished) {
                    finished = true
                    engine.destroy()
                    pendingResult.finish()
                }
            }

            // Safety timeout so BroadcastReceiver never leaks past Android's ANR window.
            mainHandler.postDelayed(cleanup, 12_000L)

            MethodChannel(engine.dartExecutor.binaryMessenger, "com.vir.medirem/platform_info")
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "is24HourFormat" -> result.success(DateFormat.is24HourFormat(appContext))
                        "timezoneSyncDone" -> {
                            result.success(null)
                            mainHandler.removeCallbacks(cleanup)
                            mainHandler.post(cleanup)
                        }
                        else -> result.notImplemented()
                    }
                }

            val entrypoint = DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:medirem/data/notifications/notification_service.dart",
                "onSystemTimezoneChanged",
            )
            engine.dartExecutor.executeDartEntrypoint(entrypoint)
        }
    }
}

