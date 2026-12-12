import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/pill_view.dart';
import '../../../data/database/app_database.dart';
import '../../medicines/data/indian_medicine_catalog.dart';
import 'fuzzy_medicine_matcher.dart';
import 'ocr_service.dart';

enum ScanConfidenceLevel { high, medium, low }

/// Scan v2 status per line (Spec §3.28 & medirem-demo.html).
enum ScanLineStatus { looksRight, checkThis, couldntRead, typedByYou }

/// Single parsed medicine line from OCR or typed search (Spec §3.28, Phase 9).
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
    this.candidateNames = const <String>[],
    this.selectedCandidateIndex = 0,
    this.status = ScanLineStatus.checkThis,
    this.snippetPngBytes,
    this.boundingBox,
    this.selected = false,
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

  /// Top up-to-3 fuzzy/catalog candidates (empty when status == couldntRead).
  final List<String> candidateNames;

  /// Index into [candidateNames], or `-1` when no readable candidate exists.
  final int selectedCandidateIndex;

  /// Explicit review status displayed with icon + text.
  final ScanLineStatus status;

  /// Cropped in-memory PNG snippet of this line from the captured frame.
  final Uint8List? snippetPngBytes;

  /// Source bounding box within the processed image (used to extract snippets).
  final Rect? boundingBox;

  /// Mandatory "I checked this" tick. Scanned lines start `false`; unticked lines
  /// are never added to the tray.
  final bool selected;

  bool get isReadyToAdd =>
      selected && selectedCandidateIndex >= 0 && name.trim().isNotEmpty;

  ScanConfidenceLevel get confidenceLevel {
    switch (status) {
      case ScanLineStatus.looksRight:
      case ScanLineStatus.typedByYou:
        return ScanConfidenceLevel.high;
      case ScanLineStatus.checkThis:
        return ScanConfidenceLevel.medium;
      case ScanLineStatus.couldntRead:
        return ScanConfidenceLevel.low;
    }
  }

  String get confidenceLabel => '${(confidence * 100).round()}%';

  bool get needsReview => status != ScanLineStatus.looksRight;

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
    bool clearCourseDays = false,
    String? instructions,
    double? stockCount,
    double? confidence,
    List<String>? candidateNames,
    int? selectedCandidateIndex,
    ScanLineStatus? status,
    Uint8List? snippetPngBytes,
    Rect? boundingBox,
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
      courseDays: clearCourseDays ? null : (courseDays ?? this.courseDays),
      instructions: instructions ?? this.instructions,
      stockCount: stockCount ?? this.stockCount,
      confidence: confidence ?? this.confidence,
      rawLine: rawLine,
      candidateNames: candidateNames ?? this.candidateNames,
      selectedCandidateIndex:
          selectedCandidateIndex ?? this.selectedCandidateIndex,
      status: status ?? this.status,
      snippetPngBytes: snippetPngBytes ?? this.snippetPngBytes,
      boundingBox: boundingBox ?? this.boundingBox,
      selected: selected ?? this.selected,
    );
  }
}

/// Neutral duplicate active-ingredient warning (Spec §1, §3.28, Phase 9).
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

/// Pure on-device parser for Indian prescriptions and medicine strip OCR text
/// (Spec §3.28, Phase 9).
class PrescriptionParser {
  PrescriptionParser._();

  static const int maxTypedNameLength = 40;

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
    r'\b([012½])\s*[-/]\s*([012½])\s*[-/]\s*([012½])(?:\s*[-/]\s*([012½]))?\b',
  );

  static final RegExp _durationPattern = RegExp(
    r'(?:for|x|×)\s*(\d{1,2})\s*(?:days?|d)\b|\b(\d{1,2})\s*(?:days?|d)\b',
    caseSensitive: false,
  );

  /// Strips HTML/markup and control characters, trims, and limits to 40 chars
  /// for manual "Use 'x' as typed" entries (Spec §3.28).
  static String sanitizeTypedMedicineName(String raw) {
    final String stripped = raw
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp('[<>&"\'`]'), '')
        .replaceAll(RegExp(r'[\x00-\x1F\x7F]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (stripped.length <= maxTypedNameLength) {
      return stripped;
    }
    return stripped.substring(0, maxTypedNameLength).trim();
  }

  /// Creates a ready-checked line created via "Type it instead".
  static ScannedMedicineCandidate buildTypedCandidate(
    String rawName, {
    required List<IndianMedicineEntry> catalogEntries,
    String idPrefix = 'typed',
    Uint8List? existingSnippet,
    String? rawLine,
    int colorSeed = 0,
  }) {
    final String clean = sanitizeTypedMedicineName(rawName);
    final IndianMedicineEntry? entry = IndianMedicineCatalog.matchFromEntries(
      catalogEntries,
      clean,
    );
    final String displayName = entry?.brand ?? clean;
    final String norm = IndianMedicineCatalog.normalize(displayName);
    final int paletteIndex = colorSeed % AppColors.pillPalette.length;
    final String colorHex = _colorToHex(AppColors.pillPalette[paletteIndex]);

    return ScannedMedicineCandidate(
      id: '${idPrefix}_${DateTime.now().microsecondsSinceEpoch}_$norm',
      name: displayName,
      strength: '',
      genericName: entry?.genericName ?? displayName,
      ingredients: entry?.ingredients ?? <String>[if (norm.isNotEmpty) norm],
      colorHex: colorHex,
      shape: PillShape.tablet,
      doseAmount: 1.0,
      unit: 'tablet',
      timesHm: const <String>['08:00'],
      isAsNeeded: false,
      ruleType: 'daily',
      instructions: '',
      stockCount: 10.0,
      confidence: 1.0,
      rawLine: rawLine ?? displayName,
      candidateNames: <String>[displayName],
      selectedCandidateIndex: 0,
      status: ScanLineStatus.typedByYou,
      snippetPngBytes: existingSnippet,
      selected: true,
    );
  }

  static List<ScannedMedicineCandidate> parseOcrText(
    String rawText, {
    required List<IndianMedicineEntry> catalogEntries,
    List<String> slotDefaults = _defaultSlotTimes,
  }) {
    final List<OcrTextLine> syntheticLines = rawText
        .split(RegExp(r'[\r\n]+'))
        .map((String l) => l.trim())
        .where((String l) => l.isNotEmpty)
        .map((String l) => OcrTextLine(text: l))
        .toList(growable: false);
    return parseOcrLines(
      syntheticLines,
      catalogEntries: catalogEntries,
      slotDefaults: slotDefaults,
    );
  }

  static List<ScannedMedicineCandidate> parseOcrLines(
    List<OcrTextLine> ocrLines, {
    required List<IndianMedicineEntry> catalogEntries,
    List<String> slotDefaults = _defaultSlotTimes,
  }) {
    final List<String> slots = slotDefaults.length == 4
        ? slotDefaults
        : _defaultSlotTimes;
    final List<OcrTextLine> lines = ocrLines
        .where((OcrTextLine l) => l.text.trim().length >= 3)
        .toList(growable: false);

    final List<ScannedMedicineCandidate> results = <ScannedMedicineCandidate>[];
    final Set<String> seenNames = <String>{};

    for (int i = 0; i < lines.length; i++) {
      final OcrTextLine ocrLine = lines[i];
      final String line = ocrLine.text.trim();
      if (_noiseLinePattern.hasMatch(line)) continue;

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

      final String nextLine = (i + 1 < lines.length)
          ? lines[i + 1].text.trim()
          : '';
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

      String nameCandidate = withoutPrefix;
      final int cutIdx = _findScheduleCutIndex(nameCandidate);
      if (cutIdx > 0) {
        nameCandidate = nameCandidate.substring(0, cutIdx).trim();
      }
      nameCandidate = _cleanMedName(nameCandidate);

      final FuzzyMatchResult fuzzy = FuzzyMedicineMatcher.matchTopCandidates(
        nameCandidate,
        catalog: catalogEntries,
        rawLine: withoutPrefix,
      );
      final List<IndianMedicineEntry> rankedEntries = fuzzy.candidates
          .map((FuzzyMedicineMatch m) => m.entry)
          .toList(growable: false);
      final IndianMedicineEntry? topCatalog = rankedEntries.isNotEmpty
          ? rankedEntries.first
          : null;

      final bool looksLikeMedicineAttempt =
          hasPrefix || strength.isNotEmpty || sched.explicit;
      final bool hasQuestionMarks = RegExp(r'\?{2,}').hasMatch(line);

      if (topCatalog == null && !looksLikeMedicineAttempt) {
        continue;
      }
      if (nameCandidate.isEmpty && topCatalog == null && !hasPrefix) {
        continue;
      }

      final bool isUnreadable =
          hasQuestionMarks ||
          (topCatalog == null &&
              nameCandidate.replaceAll(RegExp(r'[^a-zA-Z]'), '').length < 3);

      final String displayName;
      final List<String> candNames;
      final int selectedIdx;
      final ScanLineStatus status;
      final double confidence;

      if (isUnreadable) {
        displayName = '';
        candNames = const <String>[];
        selectedIdx = -1;
        status = ScanLineStatus.couldntRead;
        confidence = 0.20;
      } else if (topCatalog != null) {
        candNames = rankedEntries
            .map((IndianMedicineEntry e) => e.brand)
            .toList(growable: false);
        displayName = candNames.first;
        selectedIdx = 0;

        final bool highNoiseInName = RegExp(
          r'[^a-zA-Z0-9\s.+\-]',
        ).hasMatch(nameCandidate);
        final bool ocrLowConfidence =
            ocrLine.confidence != null && ocrLine.confidence! < 0.72;
        final bool ambiguousTopScore = !fuzzy.isConfident;

        if (!ambiguousTopScore && !highNoiseInName && !ocrLowConfidence) {
          status = ScanLineStatus.looksRight;
        } else {
          status = ScanLineStatus.checkThis;
        }
        confidence = fuzzy.topScore;
      } else {
        final String truncated = nameCandidate.length > maxTypedNameLength
            ? nameCandidate.substring(0, maxTypedNameLength).trim()
            : nameCandidate;
        displayName = truncated;
        candNames = truncated.isEmpty ? const <String>[] : <String>[truncated];
        selectedIdx = candNames.isEmpty ? -1 : 0;
        status = candNames.isEmpty
            ? ScanLineStatus.couldntRead
            : ScanLineStatus.checkThis;
        confidence = candNames.isEmpty ? 0.25 : 0.55;
      }

      final String dedupKey = displayName.isEmpty
          ? 'unreadable_$i'
          : IndianMedicineCatalog.normalize(displayName);
      if (displayName.isNotEmpty && !seenNames.add(dedupKey)) {
        continue;
      }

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

      final int dailyCount = sched.isAsNeeded ? 1 : sched.timesHm.length;
      final double stock = sched.courseDays != null
          ? (sched.courseDays! * dailyCount * sched.doseAmount)
          : math.max(10.0, dailyCount * 10.0);

      results.add(
        ScannedMedicineCandidate(
          id: 'scan_${results.length}_$dedupKey',
          name: displayName,
          strength: strength,
          genericName: topCatalog?.genericName ?? displayName,
          ingredients:
              topCatalog?.ingredients ??
              <String>[if (displayName.isNotEmpty) dedupKey],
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
          candidateNames: candNames,
          selectedCandidateIndex: selectedIdx,
          status: status,
          boundingBox: ocrLine.boundingBox,
          selected: false,
        ),
      );
    }

    return results;
  }

  /// Finds overlapping active ingredients across [candidates] that are ticked
  /// (`isReadyToAdd`) and [activeMedicines] (Spec §3.28, Phase 9).
  static List<DuplicateIngredientWarning> detectDuplicateIngredients({
    required List<ScannedMedicineCandidate> candidates,
    required List<Medicine> activeMedicines,
    required List<IndianMedicineEntry> catalogEntries,
  }) {
    final List<ScannedMedicineCandidate> ticked = candidates
        .where((ScannedMedicineCandidate c) => c.isReadyToAdd)
        .toList(growable: false);
    final List<ScannedMedicineCandidate> scope = ticked.isNotEmpty
        ? ticked
        : candidates
              .where(
                (ScannedMedicineCandidate c) => c.selectedCandidateIndex >= 0,
              )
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

    for (final ScannedMedicineCandidate cand in scope) {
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

    for (int i = 0; i < scope.length; i++) {
      final Set<String> ingsI = resolveIngredients(
        scope[i].name,
        scope[i].genericName,
        scope[i].ingredients,
      );
      for (int j = i + 1; j < scope.length; j++) {
        final Set<String> ingsJ = resolveIngredients(
          scope[j].name,
          scope[j].genericName,
          scope[j].ingredients,
        );
        for (final String ing in ingsI) {
          if (ingsJ.contains(ing)) {
            recordWarning(ing, scope[i].name, scope[j].name);
          }
        }
      }
    }

    return warnings;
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
