import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../l10n/app_localizations.dart';
import '../../today/application/today_view_model.dart';

/// Diagnostic snapshot of TTS availability on the current device (Phase 5B).
class TtsLanguageReport {
  const TtsLanguageReport({
    required this.appLanguageCode,
    required this.selectedLanguageTag,
    required this.supportedAppLanguageTags,
    required this.totalDeviceLanguages,
    required this.totalDeviceVoices,
    required this.canSpeak,
  });

  final String appLanguageCode;
  final String? selectedLanguageTag;
  final Map<String, String?> supportedAppLanguageTags;
  final int totalDeviceLanguages;
  final int totalDeviceVoices;
  final bool canSpeak;
}

/// Abstracts system Text-to-Speech for Easy mode (Spec §3.27 & Phase 5B).
abstract class TtsGateway {
  Future<TtsLanguageReport> probeAvailability(String appLanguageCode);
  Future<bool> speak(String text, {required String appLanguageCode});
  Future<void> stop();
  Future<void> dispose();
}

class FlutterTtsGateway implements TtsGateway {
  FlutterTtsGateway([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  static const Map<String, List<String>> _preferredLocaleTags =
      <String, List<String>>{
        'en': <String>['en-IN', 'en-US', 'en-GB', 'en'],
        'hi': <String>['hi-IN', 'hi'],
        'gu': <String>['gu-IN', 'gu'],
      };

  Future<void> _ensureConfigured() async {
    if (_configured) return;
    _configured = true;
    try {
      await _tts.awaitSpeakCompletion(false);
      await _tts.setSpeechRate(
        !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS ? 0.45 : 0.42,
      );
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (_) {}
  }

  Future<String?> _pickBestTag(
    String langCode,
    List<String> installedLower,
  ) async {
    final List<String> candidates =
        _preferredLocaleTags[langCode] ?? _preferredLocaleTags['en']!;
    for (final String tag in candidates) {
      try {
        final dynamic avail = await _tts.isLanguageAvailable(tag);
        if (avail == true || avail == 1) {
          return tag;
        }
      } catch (_) {}
      final String lower = tag.toLowerCase();
      if (installedLower.any(
        (String l) =>
            l == lower || l.startsWith('$lower-') || l.startsWith('${lower}_'),
      )) {
        return tag;
      }
    }
    return null;
  }

  @override
  Future<TtsLanguageReport> probeAvailability(String appLanguageCode) async {
    await _ensureConfigured();
    List<String> installedLower = <String>[];
    int langCount = 0;
    int voiceCount = 0;
    try {
      final dynamic langs = await _tts.getLanguages;
      if (langs is List) {
        langCount = langs.length;
        installedLower = langs
            .map((dynamic e) => e.toString().toLowerCase())
            .toList(growable: false);
      }
    } catch (_) {}
    try {
      final dynamic voices = await _tts.getVoices;
      if (voices is List) {
        voiceCount = voices.length;
      }
    } catch (_) {}

    final Map<String, String?> supported = <String, String?>{};
    for (final String code in const <String>['en', 'hi', 'gu']) {
      supported[code] = await _pickBestTag(code, installedLower);
    }
    final String normalizedCode =
        _preferredLocaleTags.containsKey(appLanguageCode)
        ? appLanguageCode
        : 'en';
    final String? chosen = supported[normalizedCode] ?? supported['en'];

    return TtsLanguageReport(
      appLanguageCode: normalizedCode,
      selectedLanguageTag: chosen,
      supportedAppLanguageTags: supported,
      totalDeviceLanguages: langCount,
      totalDeviceVoices: voiceCount,
      canSpeak: chosen != null || langCount > 0,
    );
  }

  @override
  Future<bool> speak(String text, {required String appLanguageCode}) async {
    final String clean = text.trim();
    if (clean.isEmpty) return false;
    try {
      await _ensureConfigured();
      final TtsLanguageReport report = await probeAvailability(appLanguageCode);
      final String? tag = report.selectedLanguageTag;
      if (tag != null) {
        await _tts.setLanguage(tag);
      }
      await _tts.stop();
      final dynamic result = await _tts.speak(clean);
      return result == 1 || result == true || result == null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await stop();
  }
}

final ttsGatewayProvider = Provider<TtsGateway>((Ref ref) {
  final FlutterTtsGateway gateway = FlutterTtsGateway();
  ref.onDispose(() {
    unawaited(gateway.dispose());
  });
  return gateway;
});

/// Builds clear, plain spoken text describing today's pills for Easy mode
/// (Spec §3.27 & medirem-demo.html).
String buildEasyPillsSpeechText({
  required List<DoseVm> nextGroup,
  required bool allDone,
  required AppLocalizations l10n,
  required TimeFormatPreference timePreference,
  required bool systemUses24Hour,
}) {
  if (allDone || nextGroup.isEmpty) {
    return l10n.easyTtsAllDone;
  }
  final String timeLabel = TimeFormatter.formatTime(
    nextGroup.first.dose.plannedAt,
    preference: timePreference,
    systemUses24Hour: systemUses24Hour,
  );
  final String items = nextGroup
      .map((DoseVm d) {
        final String amt = formatAmount(d.dose.amount);
        final String unit = unitLabel(d.dose.amount, d.medicine.unit);
        return '$amt $unit ${d.medicine.name}';
      })
      .join(', ');
  return l10n.easyTtsNextPills(timeLabel, items);
}
