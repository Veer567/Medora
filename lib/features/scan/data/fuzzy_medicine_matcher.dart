import 'dart:math' as math;

import '../../medicines/data/indian_medicine_catalog.dart';

/// Ranked candidate returned by [FuzzyMedicineMatcher].
class FuzzyMedicineMatch {
  const FuzzyMedicineMatch({
    required this.entry,
    required this.score,
    required this.editSimilarity,
    required this.phoneticSimilarity,
    required this.isExactOrNearExact,
  });

  final IndianMedicineEntry entry;
  final double score; // 0.0 .. 1.0
  final double editSimilarity;
  final double phoneticSimilarity;
  final bool isExactOrNearExact;
}

class FuzzyMatchResult {
  const FuzzyMatchResult({
    required this.candidates,
    required this.topScore,
    required this.isConfident,
    required this.isUncertain,
  });

  static const FuzzyMatchResult empty = FuzzyMatchResult(
    candidates: <FuzzyMedicineMatch>[],
    topScore: 0.0,
    isConfident: false,
    isUncertain: false,
  );

  /// Up to 3 best candidates sorted by score descending.
  final List<FuzzyMedicineMatch> candidates;
  final double topScore;

  /// Strong match suitable for "Looks right" (`>= confidentThreshold`).
  final bool isConfident;

  /// Moderate match requiring explicit "Check this" review (`>= minThreshold`).
  final bool isUncertain;
}

/// Fuzzy matcher combining Damerau-Levenshtein edit distance and drug-tuned
/// phonetic encoding over the bundled Indian medicine list (Spec §3.28).
class FuzzyMedicineMatcher {
  const FuzzyMedicineMatcher._();

  static const double minCandidateThreshold = 0.56;
  static const double confidentMatchThreshold = 0.86;
  static const int maxCandidates = 3;

  static final RegExp _trailingStrengthOrForm = RegExp(
    r'\b(\d+(?:\.\d+)?\s*(?:mg|mcg|g|ml|iu|k|units?)|tab\.?|tablet|cap\.?|capsule|syr\.?|syrup|sr|dsr|gp|av|plus|advance|forte|xl|lp)\b',
    caseSensitive: false,
  );

  /// Matches [query] against [catalog] using edit distance + phonetic score,
  /// returning the top 3 candidates above [minCandidateThreshold].
  static FuzzyMatchResult matchTopCandidates(
    String query, {
    required List<IndianMedicineEntry> catalog,
    String? rawLine,
  }) {
    final String cleanedQuery = IndianMedicineCatalog.normalize(query);
    if (cleanedQuery.length < 2 || catalog.isEmpty) {
      return FuzzyMatchResult.empty;
    }

    final String strippedQuery = _stripNoiseAndForms(cleanedQuery);
    final String ocrFixedQuery = _correctCommonOcrConfusions(strippedQuery);
    final String queryPhonetic = phoneticKey(ocrFixedQuery);

    final String normRaw = rawLine != null
        ? IndianMedicineCatalog.normalize(rawLine)
        : '';

    final List<FuzzyMedicineMatch> scored = <FuzzyMedicineMatch>[];

    for (final IndianMedicineEntry entry in catalog) {
      final String brandNorm = IndianMedicineCatalog.normalize(entry.brand);
      final String brandBase = _stripNoiseAndForms(brandNorm);
      final String genericNorm = IndianMedicineCatalog.normalize(
        entry.genericName,
      );
      final String genericFirst = _stripNoiseAndForms(
        genericNorm.split('+').first,
      );

      final double exactBrandBonus =
          (cleanedQuery == brandNorm || ocrFixedQuery == brandNorm) ? 1.0 : 0.0;
      if (exactBrandBonus == 1.0) {
        scored.add(
          FuzzyMedicineMatch(
            entry: entry,
            score: 0.99,
            editSimilarity: 1.0,
            phoneticSimilarity: 1.0,
            isExactOrNearExact: true,
          ),
        );
        continue;
      }

      // Compute best edit + phonetic scores across brand & generic forms.
      final double editBrand = _bestEditSim(
        <String>[cleanedQuery, strippedQuery, ocrFixedQuery],
        <String>[brandNorm, brandBase],
      );
      final double editGeneric = genericFirst.length >= 3
          ? _bestEditSim(
              <String>[cleanedQuery, strippedQuery, ocrFixedQuery],
              <String>[genericNorm, genericFirst],
            )
          : 0.0;
      final double editSim = math.max(editBrand, editGeneric * 0.94);

      final double phonBrand = _phoneticSimilarity(
        queryPhonetic,
        phoneticKey(brandBase.isEmpty ? brandNorm : brandBase),
      );
      final double phonGeneric = genericFirst.length >= 3
          ? _phoneticSimilarity(queryPhonetic, phoneticKey(genericFirst))
          : 0.0;
      final double phonSim = math.max(phonBrand, phonGeneric * 0.92);

      // Prefix & raw-line whole-word boost (e.g. Dolo vs Dolo 650).
      double bonus = 0.0;
      if (strippedQuery.length >= 3 &&
          brandBase.isNotEmpty &&
          (brandBase.startsWith(strippedQuery) ||
              strippedQuery.startsWith(brandBase))) {
        final double lenRatio =
            math.min(strippedQuery.length, brandBase.length) /
            math.max(strippedQuery.length, brandBase.length);
        bonus = 0.14 * lenRatio;
      }
      if (normRaw.isNotEmpty && brandNorm.length >= 4) {
        if (RegExp('\\b${RegExp.escape(brandNorm)}\\b').hasMatch(normRaw)) {
          bonus = math.max(bonus, 0.25);
        }
      }

      final double combined = (0.64 * editSim + 0.36 * phonSim + bonus).clamp(
        0.0,
        0.99,
      );
      if (combined >= minCandidateThreshold) {
        final bool nearExact =
            (editBrand >= 0.85 && phonBrand >= 0.80) ||
            combined >= confidentMatchThreshold;
        scored.add(
          FuzzyMedicineMatch(
            entry: entry,
            score: combined,
            editSimilarity: editSim,
            phoneticSimilarity: phonSim,
            isExactOrNearExact: nearExact,
          ),
        );
      }
    }

    if (scored.isEmpty) {
      return FuzzyMatchResult.empty;
    }

    scored.sort((FuzzyMedicineMatch a, FuzzyMedicineMatch b) {
      final int cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      return a.entry.brand.length.compareTo(b.entry.brand.length);
    });

    final List<FuzzyMedicineMatch> top = <FuzzyMedicineMatch>[];
    final Set<String> seenBrands = <String>{};
    for (final FuzzyMedicineMatch item in scored) {
      final String key = IndianMedicineCatalog.normalize(item.entry.brand);
      if (seenBrands.add(key)) {
        top.add(item);
        if (top.length >= maxCandidates) break;
      }
    }

    final FuzzyMedicineMatch best = top.first;
    final bool confident =
        best.isExactOrNearExact && best.score >= confidentMatchThreshold;

    return FuzzyMatchResult(
      candidates: top,
      topScore: best.score,
      isConfident: confident,
      isUncertain: !confident,
    );
  }

  /// Normalizes common Indian brand/generic phonetic equivalences:
  /// - `ph` -> `f`, `c(e|i|y)` -> `s`, `c` -> `k`, `qu` -> `kw`, `x` -> `ks`,
  ///   `z` -> `s`, `v/w` -> `v`, collapses duplicate letters & non-leading
  ///   vowels so sound-alike spelling errors cluster tightly.
  static String phoneticKey(String input) {
    String s = input.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (s.isEmpty) return '';

    s = s
        .replaceAll('ph', 'f')
        .replaceAll('gh', 'g')
        .replaceAll('kh', 'k')
        .replaceAll('th', 't')
        .replaceAll('dh', 'd')
        .replaceAll('qu', 'kw')
        .replaceAll('x', 'ks')
        .replaceAll('z', 's')
        .replaceAll('w', 'v')
        .replaceAllMapped(RegExp(r'c([eiy])'), (Match m) => 's${m.group(1)}')
        .replaceAll('c', 'k')
        .replaceAll('q', 'k')
        .replaceAll('y', 'i');

    // Preserve first letter, drop redundant inner vowels a/e/i/o/u, deduplicate.
    final StringBuffer out = StringBuffer(s[0]);
    String prev = s[0];
    for (int i = 1; i < s.length; i++) {
      final String ch = s[i];
      if (ch == 'a' || ch == 'e' || ch == 'i' || ch == 'o' || ch == 'u') {
        continue;
      }
      if (ch != prev) {
        out.write(ch);
        prev = ch;
      }
    }
    return out.toString();
  }

  static double _phoneticSimilarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;
    final double edit = damerauLevenshteinSimilarity(a, b);
    final double bigram = _bigramJaccard(a, b);
    return (0.65 * edit + 0.35 * bigram).clamp(0.0, 1.0);
  }

  static double _bestEditSim(List<String> queries, List<String> targets) {
    double best = 0.0;
    for (final String q in queries) {
      if (q.length < 2) continue;
      for (final String t in targets) {
        if (t.length < 2) continue;
        final double sim = damerauLevenshteinSimilarity(q, t);
        if (sim > best) best = sim;
      }
    }
    return best;
  }

  /// Optimal String Alignment (restricted Damerau-Levenshtein) similarity in `0..1`.
  static double damerauLevenshteinSimilarity(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;

    final int m = a.length;
    final int n = b.length;
    final List<List<int>> d = List<List<int>>.generate(
      m + 1,
      (_) => List<int>.filled(n + 1, 0),
    );
    for (int i = 0; i <= m; i++) {
      d[i][0] = i;
    }
    for (int j = 0; j <= n; j++) {
      d[0][j] = j;
    }
    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        final int cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        int val = math.min(
          d[i - 1][j] + 1,
          math.min(d[i][j - 1] + 1, d[i - 1][j - 1] + cost),
        );
        if (i > 1 &&
            j > 1 &&
            a.codeUnitAt(i - 1) == b.codeUnitAt(j - 2) &&
            a.codeUnitAt(i - 2) == b.codeUnitAt(j - 1)) {
          val = math.min(val, d[i - 2][j - 2] + 1);
        }
        d[i][j] = val;
      }
    }
    final int maxLen = math.max(m, n);
    return (1.0 - (d[m][n] / maxLen)).clamp(0.0, 1.0);
  }

  static double _bigramJaccard(String a, String b) {
    if (a.length < 2 || b.length < 2) return a == b ? 1.0 : 0.0;
    final Set<String> sa = <String>{
      for (int i = 0; i < a.length - 1; i++) a.substring(i, i + 2),
    };
    final Set<String> sb = <String>{
      for (int i = 0; i < b.length - 1; i++) b.substring(i, i + 2),
    };
    final int inter = sa.intersection(sb).length;
    final int union = sa.union(sb).length;
    return union == 0 ? 0.0 : inter / union;
  }

  static String _stripNoiseAndForms(String s) {
    return s
        .replaceAll(_trailingStrengthOrForm, ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _correctCommonOcrConfusions(String s) {
    // Only normalize digit->letter look-alikes within alpha words (e.g. D0l0 -> Dolo).
    return s.replaceAllMapped(RegExp(r'\b[a-z015]+\b'), (Match m) {
      final String word = m.group(0)!;
      if (RegExp(r'^\d+$').hasMatch(word)) return word;
      return word
          .replaceAll('0', 'o')
          .replaceAll('1', 'l')
          .replaceAll('5', 's');
    });
  }
}
