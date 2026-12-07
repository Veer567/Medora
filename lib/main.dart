import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'app.dart';
import 'core/logging/app_logger.dart';
import 'data/firebase/firebase_bootstrap.dart';
import 'data/home_widget/home_widget_service.dart';
import 'data/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  await FirebaseBootstrap.initializeBestEffort();
  try {
    await HomeWidget.registerInteractivityCallback(mediremHomeWidgetCallback);
  } catch (_) {}
  // Configure the device timezone before any scheduling happens.
  await ensureTimezoneConfigured();
  runApp(const ProviderScope(child: MediRemApp()));
}
