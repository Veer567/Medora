import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/logging/app_logger.dart';
import 'data/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  // Configure the device timezone before any scheduling happens.
  await ensureTimezoneConfigured();
  runApp(const ProviderScope(child: MediRemApp()));
}
