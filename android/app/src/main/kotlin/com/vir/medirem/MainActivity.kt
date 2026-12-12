package com.vir.medirem

import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.os.PowerManager
import android.text.format.DateFormat
import io.flutter.FlutterInjector
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterFragmentActivity() {
    private var lidSoundPool: SoundPool? = null
    private var lidSoundId: Int = 0
    private var lidSoundLoaded: Boolean = false
    private var pendingLidPlay: Boolean = false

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
                    "isGoogleMapsConfigured" -> {
                        val key = readMetaDataString("com.google.android.geo.API_KEY")
                        result.success(!key.isNullOrBlank() && !key.contains("YOUR_"))
                    }
                    "getPlacesApiConfig" -> {
                        val key = readMetaDataString("com.vir.medirem.GOOGLE_PLACES_API_KEY")
                            ?.trim()
                            ?.takeIf { it.isNotEmpty() && !it.contains("YOUR_") }
                            ?: ""
                        val certSha1 = readSigningCertSha1() ?: ""
                        result.success(
                            mapOf(
                                "apiKey" to key,
                                "certSha1" to certSha1
                            )
                        )
                    }
                    "initLidSound" -> {
                        result.success(ensureLidSoundPoolLoaded())
                    }
                    "playLidClack" -> {
                        result.success(playNativeLidClack())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun readMetaDataString(name: String): String? {
        return try {
            @Suppress("DEPRECATION")
            val info = packageManager.getApplicationInfo(
                packageName,
                PackageManager.GET_META_DATA
            )
            info.metaData?.getString(name)
        } catch (_: Exception) {
            null
        }
    }

    @Suppress("DEPRECATION")
    private fun readSigningCertSha1(): String? {
        return try {
            val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val info = packageManager.getPackageInfo(
                    packageName,
                    PackageManager.GET_SIGNING_CERTIFICATES
                )
                val signingInfo = info.signingInfo
                if (signingInfo == null) null
                else if (signingInfo.hasMultipleSigners()) signingInfo.apkContentsSigners
                else signingInfo.signingCertificateHistory
            } else {
                val info = packageManager.getPackageInfo(
                    packageName,
                    PackageManager.GET_SIGNATURES
                )
                info.signatures
            }
            val certBytes = signatures?.firstOrNull()?.toByteArray() ?: return null
            val digest = MessageDigest.getInstance("SHA-1").digest(certBytes)
            digest.joinToString("") { "%02X".format(it) }
        } catch (_: Exception) {
            null
        }
    }

    private fun ensureLidSoundPoolLoaded(): Boolean {
        if (lidSoundPool != null && lidSoundId != 0) {
            return true
        }
        return try {
            val attrs = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            val pool = SoundPool.Builder()
                .setMaxStreams(2)
                .setAudioAttributes(attrs)
                .build()
            pool.setOnLoadCompleteListener { sp, sampleId, status ->
                if (status == 0 && sampleId == lidSoundId) {
                    lidSoundLoaded = true
                    if (pendingLidPlay) {
                        pendingLidPlay = false
                        sp.play(sampleId, 1.0f, 1.0f, 1, 0, 1.0f)
                    }
                }
            }
            val lookupKey = try {
                FlutterInjector.instance().flutterLoader()
                    .getLookupKeyForAsset("assets/sounds/clack.wav")
            } catch (_: Exception) {
                "flutter_assets/assets/sounds/clack.wav"
            }
            val afd = applicationContext.assets.openFd(lookupKey)
            lidSoundLoaded = false
            val id = pool.load(afd, 1)
            afd.close()
            lidSoundPool = pool
            lidSoundId = id
            id != 0
        } catch (_: Exception) {
            false
        }
    }

    private fun playNativeLidClack(): Boolean {
        if (!ensureLidSoundPoolLoaded()) {
            return false
        }
        val pool = lidSoundPool ?: return false
        val id = lidSoundId
        if (id == 0) return false
        if (!lidSoundLoaded) {
            pendingLidPlay = true
            return true
        }
        return pool.play(id, 1.0f, 1.0f, 1, 0, 1.0f) != 0
    }

    override fun onDestroy() {
        lidSoundPool?.release()
        lidSoundPool = null
        lidSoundId = 0
        lidSoundLoaded = false
        super.onDestroy()
    }
}
