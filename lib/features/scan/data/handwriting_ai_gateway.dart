import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Explicit one-time/per-scan consent proof required before any cropped
/// prescription image can ever be sent off-device (Spec §3.28, Phase 9).
class ScanUploadConsent {
  const ScanUploadConsent({required this.granted, required this.grantedAtUtc});

  final bool granted;
  final DateTime grantedAtUtc;
}

class AiScannedLineDto {
  const AiScannedLineDto({
    required this.rawText,
    required this.medicineGuess,
    required this.candidates,
    required this.strength,
    required this.frequency,
    required this.duration,
    required this.confidence,
  });

  final String rawText;
  final String medicineGuess;
  final List<String> candidates;
  final String strength;
  final String frequency;
  final String duration;
  final double confidence;

  bool get isIllegible =>
      medicineGuess.toLowerCase() == 'illegible' && candidates.isEmpty;
}

class AiScanParseResult {
  const AiScanParseResult({
    this.isAvailable = true,
    this.isConsentMissing = false,
    this.lines = const <AiScannedLineDto>[],
    this.errorMessage,
  });

  const AiScanParseResult.consentRequired()
    : isAvailable = true,
      isConsentMissing = true,
      lines = const <AiScannedLineDto>[],
      errorMessage = 'Consent is required before sending any image.';

  const AiScanParseResult.notAvailableYet()
    : isAvailable = false,
      isConsentMissing = false,
      lines = const <AiScannedLineDto>[],
      errorMessage =
          'Reading handwriting with AI is not available yet. You can type the medicine name now.';

  final bool isAvailable;
  final bool isConsentMissing;
  final List<AiScannedLineDto> lines;
  final String? errorMessage;
}

/// Validates JSON returned by any future Phase 9.1 AI handwriting backend
/// strictly against Spec §3.28 before the parser touches it. Malformed or
/// over-budget payloads are discarded cleanly (`null`).
class AiScanResponseValidator {
  const AiScanResponseValidator._();

  static const int maxLines = 25;
  static const int maxFieldLength = 120;

  static String _cleanString(Object? raw) {
    if (raw is! String) return '';
    return raw
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
        .trim();
  }

  static String _bounded(Object? raw, {int maxLen = maxFieldLength}) {
    final String s = _cleanString(raw);
    if (s.length <= maxLen) return s;
    return s.substring(0, maxLen).trim();
  }

  /// Parses strictly:
  /// `{ "lines": [ { "rawText": ..., "medicineName": ..., "candidates": [...],
  ///   "strength": ..., "frequency": ..., "duration": ..., "confidence": 0..1 } ] }`
  /// Returns `null` if the payload is malformed or fails schema checks.
  static List<AiScannedLineDto>? parseAndValidate(String jsonBody) {
    if (jsonBody.trim().isEmpty || jsonBody.length > 64 * 1024) {
      return null;
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonBody);
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    final dynamic rawLines = decoded['lines'];
    if (rawLines is! List) {
      return null;
    }
    if (rawLines.length > maxLines) {
      return null;
    }

    final List<AiScannedLineDto> validated = <AiScannedLineDto>[];
    for (final dynamic item in rawLines) {
      if (item is! Map<String, dynamic>) {
        return null;
      }
      if (!item.containsKey('rawText') || !item.containsKey('medicineName')) {
        return null;
      }
      final dynamic rawTextVal = item['rawText'];
      final dynamic guessVal = item['medicineName'];
      if (rawTextVal is! String || guessVal is! String) {
        return null;
      }
      final String medicineGuess = _bounded(guessVal, maxLen: 60);
      if (medicineGuess.isEmpty) {
        return null;
      }

      final dynamic rawCands = item['candidates'];
      if (rawCands != null && rawCands is! List) {
        return null;
      }
      final List<String> candidates = <String>[];
      if (rawCands is List) {
        for (final dynamic c in rawCands) {
          if (c is! String) return null;
          final String cleanCand = _bounded(c, maxLen: 40);
          if (cleanCand.isNotEmpty &&
              cleanCand.toLowerCase() != 'illegible' &&
              !candidates.contains(cleanCand)) {
            candidates.add(cleanCand);
            if (candidates.length >= 3) break;
          }
        }
      }

      final dynamic confVal = item['confidence'];
      if (confVal != null && confVal is! num) {
        return null;
      }
      final double confidence = ((confVal as num?)?.toDouble() ?? 0.0).clamp(
        0.0,
        1.0,
      );

      validated.add(
        AiScannedLineDto(
          rawText: _bounded(rawTextVal, maxLen: 160),
          medicineGuess: medicineGuess,
          candidates: medicineGuess.toLowerCase() == 'illegible'
              ? const <String>[]
              : candidates,
          strength: _bounded(item['strength'], maxLen: 24),
          frequency: _bounded(item['frequency'], maxLen: 40),
          duration: _bounded(item['duration'], maxLen: 24),
          confidence: confidence,
        ),
      );
    }

    return validated;
  }
}

/// Gateway interface for AI handwriting reading. Enforces consent before any
/// transport call. In Phase 9, the default implementation performs ZERO network
/// calls and reports `notAvailableYet()` (Phase 9.1 implements the backend proxy).
abstract class HandwritingAiGateway {
  Future<AiScanParseResult> readHandwriting({
    required Uint8List croppedPngBytes,
    required ScanUploadConsent? consent,
  });
}

class Phase9StubHandwritingAiGateway implements HandwritingAiGateway {
  const Phase9StubHandwritingAiGateway();

  @override
  Future<AiScanParseResult> readHandwriting({
    required Uint8List croppedPngBytes,
    required ScanUploadConsent? consent,
  }) async {
    if (consent == null || !consent.granted) {
      return const AiScanParseResult.consentRequired();
    }
    return const AiScanParseResult.notAvailableYet();
  }
}

final handwritingAiGatewayProvider = Provider<HandwritingAiGateway>((Ref ref) {
  return const Phase9StubHandwritingAiGateway();
});
