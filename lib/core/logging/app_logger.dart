import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// AppLogger enforces Security Rule 4:
/// - No health data, names, tokens, or PII in logs, crash reports, or analytics.
/// - In release builds, sensitive debug logs are completely disabled (no-op).
/// - Never use raw print().
class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger('MediRem');

  /// Initialize logging configuration.
  static void init() {
    Logger.root.level = kReleaseMode ? Level.WARNING : Level.ALL;

    Logger.root.onRecord.listen((LogRecord record) {
      if (kDebugMode) {
        developer.log(
          record.message,
          time: record.time,
          level: record.level.value,
          name: record.loggerName,
          error: record.error,
          stackTrace: record.stackTrace,
        );
      } else {
        // In release mode: only severe or warning logs without PII
        if (record.level >= Level.WARNING) {
          // Output to platform crash/logging sink if configured in later phases
        }
      }
    });
  }

  /// Informational log (debug only)
  static void info(String message) {
    _logger.info(message);
  }

  /// Warning log
  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.warning(message, error, stackTrace);
  }

  /// Severe error log
  static void severe(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.severe(message, error, stackTrace);
  }
}
