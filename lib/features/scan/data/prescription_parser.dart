import 'dart:math' as math;

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../medicines/data/indian_medicine_catalog.dart';

enum ScanConfidenceLevel { high, medium, low }

/// Single parsed medicine candidate from OCR text (Spec §3.6, Phase 9).
class ScannedMedicineCandidate {
  const ScannedMedicineCandidate({
    required this.id,
    required this.name,
    required this.strength,
    required this.genericName,
    required this.ingredients,
    required this.colorHex,
    required this.shape,
    required this.doseAmount,
    required this.unit,
    required this.timesHm,
    required this.isAsNeeded,
    required this.ruleType,
    this.courseDays,
    required this.instructions,
    required this.stockCount,
    required this.confidence,
    required this.rawLine,
    this.selected = true,
  });

  final String id;
  final String name;
  final String strength;
  final String genericName;
  final List<String> ingredients;
  final String colorHex;
  final PillShape shape;
  final double doseAmount;
  final String unit;
  final List<String> timesHm;
  final bool isAsNeeded;
  final String ruleType; // 'daily' | 'courseDays'
  final int? courseDays;
  final String instructions;
  final double stockCount;
  final double confidence; // 0.0 .. 1.0
  final String rawLine;
  final bool selected;

  ScanConfidenceLevel get confidenceLevel {
    if (confidence >= 0.85) return ScanConfidenceLevel.high;
    if (confidence >= 0.65) return ScanConfidenceLevel.medium;
    return ScanConfidenceLevel.low;
  }

  String get confidenceLabel => '${(confidence * 100).round()}%';

  bool get needsReview => confidence < 0.85;

  String scheduleSummary(String Function(String hm) formatHm) {
    if (isAsNeeded) return 'Only when needed';
    final String timesStr = timesHm.map(formatHm).join(', ');
    if (ruleType == 'courseDays' && courseDays != null) {
      return '$timesStr · $courseDays days';
    }
    return '$timesStr · Daily';
  }

  ScannedMedicineCandidate copyWith({
    String? name,
    String? strength,
    String? genericName,
    List<String>? ingredients,
    String? colorHex,
    PillShape? shape,
    double? doseAmount,
    String? unit,
    List<String>? timesHm,
    bool? isAsNeeded,
    String? ruleType,
    int? courseDays,
    String? instructions,
    double? stockCount,
    double? confidence,
    bool? selected,
  }) {
    return ScannedMedicineCandidate(
      id: id,
      name: name ?? this.name,
      strength: strength ?? this.strength,
      genericName: genericName ?? this.genericName,
      ingredients: ingredients ?? this.ingredients,
      colorHex: colorHex ?? this.colorHex,
      shape: shape ?? this.shape,
      doseAmount: doseAmount ?? this.doseAmount,
      unit: unit ?? this.unit,
      timesHm: timesHm ?? this.timesHm,
      isAsNeeded: isAsNeeded ?? this.isAsNeeded,
      ruleType: ruleType ?? this.ruleType,
      courseDays: courseDays ?? this.courseDays,
      instructions: instructions ?? this.instructions,
      stockCount: stockCount ?? this.stockCount,
      confidence: confidence ?? this.confidence,
      rawLine: rawLine,
      selected: selected ?? this.selected,
    );
  }
}

/// Neutral duplicate active-ingredient warning (Spec §1, §3.6, Phase 9).
class DuplicateIngredientWarning {
  const DuplicateIngredientWarning({
    required this.ingredient,
    required this.firstMedicine,
    required this.secondMedicine,
  });

  final String ingredient;
  final String firstMedicine;
  final String secondMedicine;

  String get message =>
      '$firstMedicine and $secondMedicine both contain $ingredient. Check with your doctor or pharmacist before taking both.';
}

/// Pure on-device parser for Indian prescriptions and medicine strip OCR text.
class PrescriptionParser {
  PrescriptionParser._();

  static const List<String> _defaultSlotTimes = <String>[
    '08:00',
    '13:30',
    '20:00',
    '21:30',
  ];

  static final RegExp _noiseLinePattern = RegExp(
    r'^(dr\.?|rx|patient|name|age|sex|date|mfg|exp|batch|lot|mrp|rs\.?|inr|keep out|store in|schedule [gh]|for external|warning|dosage|signature|reg\.? no|clinic|hospital|address|phone|mob|email|each (uncoated|film|tablet|capsule)|composition|manufactured)',
    caseSensitive: false,
  );

  static final RegExp _medPrefixPattern = RegExp(
    r'^\s*(tab\.?|tablet|cap\.?|capsule|syr\.?|syrup|inj\.?|injection|drop|drops|oint\.?|gel|inhaler|resp\.?)\b[\s:.-]*',
    caseSensitive: false,
  );

  static final RegExp _strengthPattern = RegExp(
    r'\b(\d+(?:,\d{3})*(?:\.\d+)?)\s*(mg|mcg|g|ml|iu|k)\b',
    caseSensitive: false,
  );

  static final RegExp _dashSchedulePattern = RegExp(
    r'\b([012½])-([012½])-([012½])(?:-([012½]))?\b',
  );

  static final RegExp _durationPattern = RegExp(
    r'(?:for|x|×)\s*(\d{1,2})\s*(?:days?|d)\b|\b(\d{1,2})\s*days?\b',
    caseSensitive: false,
  );

  static List<ScannedMedicineCandidate> parseOcrText(
    String rawText, {
    required List<IndianMedicineEntry> catalogEntries,
    List<String> slotDefaults = _defaultSlotTimes,
  }) {
    final List<String> slots = slotDefaults.length == 4
        ? slotDefaults
        : _defaultSlotTimes;
    final List<String> lines = rawText
        .split(RegExp(r'[\r\n]+'))
        .map((String l) => l.trim())
        .where((String l) => l.length >= 3)
        .toList(growable: false);

    final List<ScannedMedicineCandidate> results = <ScannedMedicineCandidate>[];
    final Set<String> seenNames = <String>{};

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];
      if (_noiseLinePattern.hasMatch(line)) continue;

      // Strip numbering prefixes like "1)", "1.", "-"
      final String cleanedLine = line
          .replaceFirst(RegExp(r'^\s*(?:\d+[.)]|[-•*])\s*'), '')
          .trim();
      if (cleanedLine.length < 3 || _noiseLinePattern.hasMatch(cleanedLine)) {
        continue;
      }

      final bool hasPrefix = _medPrefixPattern.hasMatch(cleanedLine);
      final String withoutPrefix = cleanedLine
          .replaceFirst(_medPrefixPattern, '')
          .trim();

      // Look ahead to the next line for schedule/strength only if current line
      // lacks an explicit schedule and nextLine looks purely like a schedule.
      final String nextLine = (i + 1 < lines.length) ? lines[i + 1] : '';
      final bool currentHasSchedule = _findScheduleCutIndex(cleanedLine) >= 0;
      final String contextLine =
          (!currentHasSchedule && _looksLikeScheduleOnly(nextLine))
          ? '$cleanedLine $nextLine'
          : cleanedLine;

      final _ScheduleExtraction sched = _extractSchedule(
        contextLine,
        slots: slots,
      );
      final RegExpMatch? strengthMatch = _strengthPattern.firstMatch(
        withoutPrefix,
      );
      final String strength = strengthMatch != null
          ? '${strengthMatch.group(1)} ${strengthMatch.group(2)!.toLowerCase() == 'iu' ? 'IU' : strengthMatch.group(2)!.toLowerCase()}'
          : '';

      // Extract name portion before schedule/duration/instructions tokens.
      String nameCandidate = withoutPrefix;
      final int cutIdx = _findScheduleCutIndex(nameCandidate);
      if (cutIdx > 0) {
        nameCandidate = nameCandidate.substring(0, cutIdx).trim();
      }
      if (strengthMatch != null &&
          strengthMatch.end <= nameCandidate.length &&
          nameCandidate.length > strengthMatch.end + 1) {
        // Keep strength separate unless part of well-known brand like Dolo 650
      }
      nameCandidate = _cleanMedName(nameCandidate);

      final IndianMedicineEntry? catalogMatch = _findCatalogMatch(
        catalogEntries,
        nameCandidate,
        rawLine: withoutPrefix,
      );

      if (catalogMatch == null && !hasPrefix && strength.isEmpty) {
        // Skip generic non-medicine prose lines (doctor notes, clinics, headers).
        continue;
      }
      if (nameCandidate.isEmpty && catalogMatch == null) {
        continue;
      }

      final String displayName = catalogMatch?.brand ?? nameCandidate;
      final String dedupKey = IndianMedicineCatalog.normalize(displayName);
      if (dedupKey.isEmpty || seenNames.contains(dedupKey)) continue;
      seenNames.add(dedupKey);

      final bool isLiquid = RegExp(
        r'\b(syr\.?|syrup|ml|drops?)\b',
        caseSensitive: false,
      ).hasMatch(cleanedLine);
      final bool isCapsule = RegExp(
        r'\b(cap\.?|capsule)\b',
        caseSensitive: false,
      ).hasMatch(cleanedLine);

      final PillShape shape = isCapsule
          ? PillShape.capsule
          : isLiquid
          ? PillShape.oval
          : PillShape.tablet;
      final String unit = isCapsule
          ? 'capsule'
          : isLiquid
          ? 'ml'
          : 'tablet';

      final int paletteIndex = results.length % AppColors.pillPalette.length;
      final String colorHex = _colorToHex(AppColors.pillPalette[paletteIndex]);

      double confidence = 0.45;
      if (catalogMatch != null) {
        confidence += 0.35;
        if (IndianMedicineCatalog.normalize(catalogMatch.brand) == dedupKey) {
          confidence += 0.08;
        }
      } else if (hasPrefix) {
        confidence += 0.14;
      }
      if (sched.explicit) confidence += 0.10;
      if (strength.isNotEmpty) confidence += 0.05;
      if (RegExp(r'[^a-zA-Z0-9\s.+\-]').hasMatch(nameCandidate)) {
        confidence -= 0.08;
      }
      confidence = confidence.clamp(0.35, 0.99);

      final int dailyCount = sched.isAsNeeded ? 1 : sched.timesHm.length;
      final double stock = sched.courseDays != null
          ? (sched.courseDays! * dailyCount * sched.doseAmount)
          : math.max(10.0, dailyCount * 10.0);

      results.add(
        ScannedMedicineCandidate(
          id: 'scan_${results.length}_$dedupKey',
          name: displayName,
          strength: strength,
          genericName: catalogMatch?.genericName ?? displayName,
          ingredients: catalogMatch?.ingredients ?? <String>[dedupKey],
          colorHex: colorHex,
          shape: shape,
          doseAmount: sched.doseAmount,
          unit: unit,
          timesHm: sched.timesHm,
          isAsNeeded: sched.isAsNeeded,
          ruleType: sched.courseDays != null ? 'courseDays' : 'daily',
          courseDays: sched.courseDays,
          instructions: sched.instructions,
          stockCount: stock,
          confidence: confidence,
          rawLine: line,
        ),
      );
    }

    return results;
  }

  /// Finds overlapping active ingredients within [candidates] and against
  /// [activeMedicines] (Spec §3.6, Phase 9).
  static List<DuplicateIngredientWarning> detectDuplicateIngredients({
    required List<ScannedMedicineCandidate> candidates,
    required List<Medicine> activeMedicines,
    required List<IndianMedicineEntry> catalogEntries,
  }) {
    final List<ScannedMedicineCandidate> selected = candidates
        .where((ScannedMedicineCandidate c) => c.selected)
        .toList(growable: false);
    final List<DuplicateIngredientWarning> warnings =
        <DuplicateIngredientWarning>[];
    final Set<String> seenPairs = <String>{};

    Set<String> resolveIngredients(
      String name,
      String genericName,
      List<String> base,
    ) {
      final Set<String> out = <String>{};
      for (final String ing in base) {
        final String clean = IndianMedicineCatalog.normalize(ing);
        if (clean.length >= 3) out.add(clean);
      }
      final IndianMedicineEntry? match = IndianMedicineCatalog.matchFromEntries(
        catalogEntries,
        name,
        genericFallback: genericName,
      );
      if (match != null) {
        for (final String ing in match.ingredients) {
          final String clean = IndianMedicineCatalog.normalize(ing);
          if (clean.length >= 3) out.add(clean);
        }
      }
      if (out.isEmpty && genericName.trim().isNotEmpty) {
        for (final String part in genericName.split('+')) {
          final String clean = IndianMedicineCatalog.normalize(part);
          if (clean.length >= 3) out.add(clean);
        }
      }
      return out;
    }

    void recordWarning(String ing, String a, String b) {
      if (IndianMedicineCatalog.normalize(a) ==
          IndianMedicineCatalog.normalize(b)) {
        return;
      }
      final List<String> pair = <String>[a, b]..sort();
      final String key = '$ing|${pair[0]}|${pair[1]}';
      if (seenPairs.add(key)) {
        warnings.add(
          DuplicateIngredientWarning(
            ingredient: ing,
            firstMedicine: a,
            secondMedicine: b,
          ),
        );
      }
    }

    // 1. Check scanned batch against existing active medicines on the tray.
    for (final ScannedMedicineCandidate cand in selected) {
      final Set<String> candIngs = resolveIngredients(
        cand.name,
        cand.genericName,
        cand.ingredients,
      );
      for (final Medicine active in activeMedicines) {
        if (active.status != 'active') continue;
        final Set<String> activeIngs = resolveIngredients(
          active.name,
          active.genericName,
          const <String>[],
        );
        for (final String ing in candIngs) {
          if (activeIngs.contains(ing)) {
            recordWarning(ing, cand.name, active.name);
          }
        }
      }
    }

    // 2. Check within the scanned batch itself.
    for (int i = 0; i < selected.length; i++) {
      final Set<String> ingsI = resolveIngredients(
        selected[i].name,
        selected[i].genericName,
        selected[i].ingredients,
      );
      for (int j = i + 1; j < selected.length; j++) {
        final Set<String> ingsJ = resolveIngredients(
          selected[j].name,
          selected[j].genericName,
          selected[j].ingredients,
        );
        for (final String ing in ingsI) {
          if (ingsJ.contains(ing)) {
            recordWarning(ing, selected[i].name, selected[j].name);
          }
        }
      }
    }

    return warnings;
  }

  static IndianMedicineEntry? _findCatalogMatch(
    List<IndianMedicineEntry> entries,
    String candidateName, {
    required String rawLine,
  }) {
    final IndianMedicineEntry? direct = IndianMedicineCatalog.matchFromEntries(
      entries,
      candidateName,
    );
    if (direct != null) return direct;

    // Normalize common OCR digit/letter confusions (O<->0, l<->1) & strip hyphens.
    final String normLine = IndianMedicineCatalog.normalize(rawLine);
    IndianMedicineEntry? longestMatch;
    int longestLen = 0;
    for (final IndianMedicineEntry entry in entries) {
      final String b = IndianMedicineCatalog.normalize(entry.brand);
      if (b.length < 4) continue;
      final RegExp wordPattern = RegExp('\\b${RegExp.escape(b)}\\b');
      if (wordPattern.hasMatch(normLine) && b.length > longestLen) {
        longestMatch = entry;
        longestLen = b.length;
      }
    }
    return longestMatch;
  }

  static bool _looksLikeScheduleOnly(String line) {
    final String trimmed = line.trim();
    if (trimmed.isEmpty) return false;
    if (RegExp(r'^\s*(?:\d+[.)]|[-•*])\s*').hasMatch(trimmed) ||
        _medPrefixPattern.hasMatch(trimmed)) {
      return false;
    }
    return RegExp(
      r'^(?:\d|[½¼]|0\.5)\s*[-/]\s*(?:\d|[½¼]|0\.5)\s*[-/]|'
      r'^(od|bd|bid|tds|tid|qid|hs|sos|prn|once|twice|thrice|after|before|with|empty|take|use)\b',
      caseSensitive: false,
    ).hasMatch(trimmed);
  }

  static int _findScheduleCutIndex(String input) {
    final List<RegExp> markers = <RegExp>[
      _dashSchedulePattern,
      RegExp(
        r'\b(od|bd|bid|tds|tid|qid|hs|sos|prn|once|twice|thrice|daily|weekly)\b',
        caseSensitive: false,
      ),
      _durationPattern,
      RegExp(
        r'\b(after food|before food|with food|empty stomach|at bedtime|ac|pc)\b',
        caseSensitive: false,
      ),
    ];
    int earliest = -1;
    for (final RegExp re in markers) {
      final RegExpMatch? m = re.firstMatch(input);
      if (m != null && (earliest == -1 || m.start < earliest)) {
        earliest = m.start;
      }
    }
    return earliest;
  }

  static String _cleanMedName(String raw) {
    final String cleaned = raw
        .replaceAll(RegExp(r'^[-\s:.,]+|[-\s:.,]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.length <= 60) return cleaned;
    return cleaned.substring(0, 60).trim();
  }

  static _ScheduleExtraction _extractSchedule(
    String text, {
    required List<String> slots,
  }) {
    final List<String> times = <String>[];
    double doseAmount = 1.0;
    bool explicit = false;
    bool isAsNeeded = false;

    final RegExpMatch? dashMatch = _dashSchedulePattern.firstMatch(text);
    if (dashMatch != null) {
      explicit = true;
      for (int idx = 0; idx < 4; idx++) {
        final String? g = dashMatch.group(idx + 1);
        if (g != null && g != '0') {
          times.add(slots[idx]);
          if (g == '½') {
            doseAmount = 0.5;
          } else if (g == '2') {
            doseAmount = 2.0;
          }
        }
      }
    } else if (RegExp(
      r'\b(sos|prn|when needed)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      isAsNeeded = true;
    } else if (RegExp(
      r'\b(qid|4\s*times)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      times.addAll(slots);
    } else if (RegExp(
      r'\b(tds|tid|thrice)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      times.addAll(<String>[slots[0], slots[1], slots[3]]);
    } else if (RegExp(
      r'\b(bd|bid|twice)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      times.addAll(<String>[slots[0], slots[3]]);
    } else if (RegExp(
      r'\b(hs|bedtime|night)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      times.add(slots[3]);
    } else if (RegExp(
      r'\b(od|once|daily)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      explicit = true;
      times.add(slots[0]);
    }

    if (!isAsNeeded && times.isEmpty) {
      times.add(slots[0]);
    }

    int? courseDays;
    final RegExpMatch? dur = _durationPattern.firstMatch(text);
    if (dur != null) {
      final int? parsed = int.tryParse(dur.group(1) ?? dur.group(2) ?? '');
      if (parsed != null && parsed >= 1 && parsed <= 60) {
        courseDays = parsed;
      }
    }

    String instructions = '';
    if (RegExp(
      r'\b(before food|before meal|before breakfast|\bac\b)',
      caseSensitive: false,
    ).hasMatch(text)) {
      instructions = 'Before food';
    } else if (RegExp(
      r'\b(empty stomach)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      instructions = 'Empty stomach';
    } else if (RegExp(
      r'\b(after food|after meal|after dinner|after lunch|\bpc\b)',
      caseSensitive: false,
    ).hasMatch(text)) {
      instructions = 'After food';
    } else if (RegExp(
      r'\b(with food|with meal|with breakfast)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      instructions = 'With food';
    } else if (RegExp(
      r'\b(at bedtime|\bhs\b)\b',
      caseSensitive: false,
    ).hasMatch(text)) {
      instructions = 'At bedtime';
    }

    return _ScheduleExtraction(
      timesHm: times,
      doseAmount: doseAmount,
      explicit: explicit,
      isAsNeeded: isAsNeeded,
      courseDays: courseDays,
      instructions: instructions,
    );
  }

  static String _colorToHex(dynamic color) {
    final int argb = (color.toARGB32() as int) & 0xFFFFFF;
    return '#${argb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}

class _ScheduleExtraction {
  const _ScheduleExtraction({
    required this.timesHm,
    required this.doseAmount,
    required this.explicit,
    required this.isAsNeeded,
    required this.courseDays,
    required this.instructions,
  });

  final List<String> timesHm;
  final double doseAmount;
  final bool explicit;
  final bool isAsNeeded;
  final int? courseDays;
  final String instructions;
}
