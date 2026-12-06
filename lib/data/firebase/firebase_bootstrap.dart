import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../core/logging/app_logger.dart';

@pragma('vm:entry-point')
Future<void> _mediremFcmBackgroundHandler(RemoteMessage message) async {
  // Opaque payloads only; never log medicine names, tokens, or PII.
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }
}

/// Best-effort Firebase initialization & App Check activation.
///
/// Guest mode and local tests continue working seamlessly even when native
/// Google Services config files are absent (e.g. headless CI builds).
class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _attempted = false;

  static bool get isReady => Firebase.apps.isNotEmpty;

  static Future<bool> initializeBestEffort() async {
    if (_attempted) return isReady;
    _attempted = true;

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      if (Firebase.apps.isEmpty) return false;

      if (!kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS)) {
        try {
          await FirebaseAppCheck.instance.activate(
            providerAndroid: kDebugMode
                ? const AndroidDebugProvider()
                : const AndroidPlayIntegrityProvider(),
            providerApple: kDebugMode
                ? const AppleDebugProvider()
                : const AppleAppAttestWithDeviceCheckFallbackProvider(),
          );
        } catch (e) {
          AppLogger.info('AppCheck activation skipped: ${e.runtimeType}');
        }

        FirebaseMessaging.onBackgroundMessage(_mediremFcmBackgroundHandler);
      }
      return true;
    } catch (e) {
      AppLogger.info('Firebase init skipped (guest mode): ${e.runtimeType}');
      return false;
    }
  }
}
