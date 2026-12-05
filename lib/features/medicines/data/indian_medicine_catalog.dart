import 'dart:convert';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String kMedicineInfoAssetPath = 'assets/data/indian_medicines.json';

/// Required disclaimer attached to every bundled medicine entry (Phase 8).
const String kMedicineInfoNotice =
    'Informational, not advice. Follow your prescription and check with your doctor or pharmacist.';

/// Single entry from the offline Indian medicine guide.
class IndianMedicineEntry {
  const IndianMedicineEntry({
    required this.brand,
    required this.genericName,
    required this.ingredients,
    required this.summary,
    this.notice = kMedicineInfoNotice,
  });

  factory IndianMedicineEntry.fromJson(Map<String, dynamic> map) {
    final String brand = (map['brand'] as String? ?? '').trim();
    final String generic = (map['generic'] as String? ?? '').trim();
    final String summary = (map['summary'] as String? ?? '').trim();
    final List<String> ingredients =
        (map['ingredients'] as List<dynamic>? ?? const <dynamic>[])
            .map((dynamic e) => e.toString().trim().toLowerCase())
            .where((String s) => s.isNotEmpty)
            .toList(growable: false);
    final String? customNotice = (map['notice'] as String?)?.trim();
    return IndianMedicineEntry(
      brand: brand,
      genericName: generic.isEmpty ? brand : generic,
      ingredients: ingredients,
      summary: summary,
      notice: (customNotice == null || customNotice.isEmpty)
          ? kMedicineInfoNotice
          : customNotice,
    );
  }

  final String brand;
  final String genericName;
  final List<String> ingredients;
  final String summary;
  final String notice;

  static const String informationalTag = 'Informational, not advice';
}

/// Purely offline loader and matcher over [kMedicineInfoAssetPath].
///
/// Never sends any network request and never leaks user medicine names.
class IndianMedicineCatalog {
  IndianMedicineCatalog({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static List<IndianMedicineEntry>? _sharedRootCache;

  final AssetBundle _bundle;
  List<IndianMedicineEntry>? _cache;

  List<IndianMedicineEntry>? get cachedEntries =>
      _cache ?? (identical(_bundle, rootBundle) ? _sharedRootCache : null);

  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _stripUnits(String normalized) {
    return normalized
        .replaceAll(
          RegExp(r'\b\d+(?:\.\d+)?\s*(mg|mcg|g|ml|iu|k|units?)\b'),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  Future<List<IndianMedicineEntry>> loadAll() {
    final List<IndianMedicineEntry>? existing = cachedEntries;
    if (existing != null) {
      _cache = existing;
      return SynchronousFuture<List<IndianMedicineEntry>>(existing);
    }

    return _bundle.loadString(kMedicineInfoAssetPath).then((String raw) {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      final List<IndianMedicineEntry> parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(IndianMedicineEntry.fromJson)
          .where((IndianMedicineEntry e) => e.brand.isNotEmpty)
          .toList(growable: false);
      _cache = parsed;
      if (identical(_bundle, rootBundle)) {
        _sharedRootCache = parsed;
      }
      return parsed;
    });
  }

  Future<IndianMedicineEntry?> lookupBestMatch(
    String name, {
    String? genericFallback,
  }) async {
    final List<IndianMedicineEntry> entries = await loadAll();
    return matchFromEntries(entries, name, genericFallback: genericFallback);
  }

  /// Synchronous best-match helper over already loaded [entries].
  static IndianMedicineEntry? matchFromEntries(
    List<IndianMedicineEntry> entries,
    String name, {
    String? genericFallback,
  }) {
    final List<String> candidates = <String>[
      name,
      if (genericFallback != null && genericFallback.trim().isNotEmpty)
        genericFallback,
    ];

    for (final String candidate in candidates) {
      final String norm = normalize(candidate);
      if (norm.isEmpty) continue;
      final String base = _stripUnits(norm);

      for (final IndianMedicineEntry e in entries) {
        final String eb = normalize(e.brand);
        if (eb == norm || (base.isNotEmpty && eb == base)) {
          return e;
        }
      }
      for (final IndianMedicineEntry e in entries) {
        final String ebBase = _stripUnits(normalize(e.brand));
        final String eg = normalize(e.genericName);
        if ((base.isNotEmpty && ebBase == base) ||
            eg == norm ||
            (base.isNotEmpty && eg == base)) {
          return e;
        }
      }
      if (base.length >= 3) {
        for (final IndianMedicineEntry e in entries) {
          final String eb = normalize(e.brand);
          if (eb.startsWith(base) || base.startsWith(eb)) {
            return e;
          }
        }
      }
    }
    return null;
  }

  /// Offline search across brand, generic name, and active ingredients.
  Future<List<IndianMedicineEntry>> search(
    String query, {
    int limit = 30,
  }) async {
    final List<IndianMedicineEntry> entries = await loadAll();
    return searchEntries(entries, query, limit: limit);
  }

  /// Synchronous search helper over already loaded [entries].
  static List<IndianMedicineEntry> searchEntries(
    List<IndianMedicineEntry> entries,
    String query, {
    int limit = 30,
  }) {
    final String norm = normalize(query);
    if (norm.isEmpty) {
      return entries.take(limit).toList(growable: false);
    }

    final String base = _stripUnits(norm);
    final List<(int score, IndianMedicineEntry entry)> scored =
        <(int, IndianMedicineEntry)>[];

    for (final IndianMedicineEntry e in entries) {
      final String b = normalize(e.brand);
      final String g = normalize(e.genericName);
      int score = 99;
      if (b == norm || (base.isNotEmpty && b == base)) {
        score = 0;
      } else if (b.startsWith(norm) ||
          (base.isNotEmpty && b.startsWith(base))) {
        score = 1;
      } else if (g == norm || g.startsWith(norm)) {
        score = 2;
      } else if (e.ingredients.any((String ing) => ing.contains(norm))) {
        score = 3;
      } else if (b.contains(norm) || g.contains(norm)) {
        score = 4;
      }
      if (score < 99) {
        scored.add((score, e));
      }
    }

    scored.sort(((int, IndianMedicineEntry) a, (int, IndianMedicineEntry) b) {
      final int c = a.$1.compareTo(b.$1);
      if (c != 0) return c;
      return a.$2.brand.compareTo(b.$2.brand);
    });

    return scored
        .take(limit)
        .map(((int, IndianMedicineEntry) x) => x.$2)
        .toList(growable: false);
  }
}

final indianMedicineCatalogProvider = Provider<IndianMedicineCatalog>((
  Ref ref,
) {
  return IndianMedicineCatalog();
});

final indianMedicineListProvider = FutureProvider<List<IndianMedicineEntry>>((
  Ref ref,
) {
  return ref.watch(indianMedicineCatalogProvider).loadAll();
});
