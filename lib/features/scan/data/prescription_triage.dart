import 'dart:math' as math;

import '../../medicines/data/indian_medicine_catalog.dart';
import 'fuzzy_medicine_matcher.dart';

/// Assessment produced after on-device OCR to decide whether to proceed straight
/// to Review or offer the Handwriting triage options (Spec §3.28).
class TriageAssessment {
  const TriageAssessment({
    required this.isLikelyHandwritten,
    required this.matchedWords,
    required this.totalWords,
    required this.matchRatio,
    this.averageOcrConfidence,
  });

  final bool isLikelyHandwritten;
  final int matchedWords;
  final int totalWords;
  final double matchRatio;
  final double? averageOcrConfidence;
}

/// Evaluates how much of on-device OCR text matches the bundled medicine catalog
/// and standard prescription vocabulary (Spec §3.28, Phase 9).
class PrescriptionTriage {
  const PrescriptionTriage._();

  /// Starting threshold from Spec §3.28 (40%); words matching below this share
  /// trigger the handwriting triage sheet.
  static const double defaultMatchThreshold = 0.40;

  static const Set<String> _commonRxWords = <String>{
    'rx',
    'dr',
    'tab',
    'tabs',
    'tablet',
    'tablets',
    'cap',
    'caps',
    'capsule',
    'capsules',
    'syr',
    'syrup',
    'inj',
    'injection',
    'drop',
    'drops',
    'oint',
    'ointment',
    'gel',
    'inhaler',
    'od',
    'bd',
    'bid',
    'tds',
    'tid',
    'qid',
    'hs',
    'sos',
    'prn',
    'ac',
    'pc',
    'mg',
    'mcg',
    'ml',
    'iu',
    'gm',
    'day',
    'days',
    'week',
    'weeks',
    'daily',
    'once',
    'twice',
    'thrice',
    'morning',
    'noon',
    'afternoon',
    'evening',
    'night',
    'bedtime',
    'after',
    'before',
    'with',
    'food',
    'meal',
    'meals',
    'breakfast',
    'lunch',
    'dinner',
    'empty',
    'stomach',
    'water',
    'for',
    'take',
    'use',
    'when',
    'needed',
    'fever',
    'pain',
  };

  static final RegExp _tokenRegex = RegExp(r'[a-zA-Z][a-zA-Z0-9]{1,}');

  static TriageAssessment evaluate(
    String rawOcrText, {
    required List<IndianMedicineEntry> catalog,
    List<double?> lineConfidences = const <double?>[],
    double threshold = defaultMatchThreshold,
  }) {
    final Set<String> catalogWordSet = _buildCatalogWordSet(catalog);
    final List<String> tokens = _tokenRegex
        .allMatches(rawOcrText)
        .map((RegExpMatch m) => m.group(0)!.toLowerCase())
        .toList(growable: false);

    final int totalWords = tokens.length;
    int matchedWords = 0;
    for (final String token in tokens) {
      if (_commonRxWords.contains(token) || catalogWordSet.contains(token)) {
        matchedWords++;
        continue;
      }
      if (token.length >= 4) {
        final FuzzyMatchResult fuzzy = FuzzyMedicineMatcher.matchTopCandidates(
          token,
          catalog: catalog,
        );
        if (fuzzy.candidates.isNotEmpty && fuzzy.topScore >= 0.78) {
          matchedWords++;
        }
      }
    }

    final double ratio = totalWords == 0 ? 0.0 : matchedWords / totalWords;

    // Use recognition confidence ONLY when the platform actually exposes it
    // (Android exposes TextLine.confidence, iOS returns null).
    final List<double> realConfs = lineConfidences.whereType<double>().toList();
    final double? avgConf = realConfs.isEmpty
        ? null
        : realConfs.reduce((double a, double b) => a + b) / realConfs.length;

    final bool likelyHandwritten =
        totalWords == 0 ||
        ratio < threshold ||
        (avgConf != null &&
            avgConf < 0.45 &&
            ratio < math.min(0.60, threshold + 0.15));

    return TriageAssessment(
      isLikelyHandwritten: likelyHandwritten,
      matchedWords: matchedWords,
      totalWords: totalWords,
      matchRatio: ratio,
      averageOcrConfidence: avgConf,
    );
  }

  static Set<String> _buildCatalogWordSet(List<IndianMedicineEntry> catalog) {
    final Set<String> words = <String>{};
    for (final IndianMedicineEntry entry in catalog) {
      for (final String source in <String>[
        entry.brand,
        entry.genericName,
        ...entry.ingredients,
      ]) {
        for (final RegExpMatch m in _tokenRegex.allMatches(source)) {
          final String w = m.group(0)!.toLowerCase();
          if (w.length >= 2) {
            words.add(w);
          }
        }
      }
    }
    return words;
  }
}
