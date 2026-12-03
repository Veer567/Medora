package com.vir.medirem

import android.os.Build
import android.os.PowerManager
import android.text.format.DateFormat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.vir.medirem/platform_info")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "is24HourFormat" -> result.success(DateFormat.is24HourFormat(applicationContext))
                    "isIgnoringBatteryOptimizations" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val pm = applicationContext.getSystemService(PowerManager::class.java)
                            result.success(pm?.isIgnoringBatteryOptimizations(applicationContext.packageName) ?: false)
                        } else {
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
