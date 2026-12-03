package com.vir.medirem

import android.text.format.DateFormat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.vir.medirem/platform_info")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "is24HourFormat" -> result.success(DateFormat.is24HourFormat(applicationContext))
                    else -> result.notImplemented()
                }
            }
    }
}
