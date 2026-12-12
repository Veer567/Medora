import '../../medicines/data/indian_medicine_catalog.dart';
import 'prescription_parser.dart';

class ScanEvalSample {
  const ScanEvalSample({
    required this.label,
    required this.ocrText,
    required this.expectedNamePart,
    this.expectedStrength,
    this.expectedTimesCount,
    this.expectedAsNeeded = false,
    this.expectedCourseDays,
    this.expectUncertain = false,
  });

  final String label;
  final String ocrText;
  final String expectedNamePart;
  final String? expectedStrength;
  final int? expectedTimesCount;
  final bool expectedAsNeeded;
  final int? expectedCourseDays;
  final bool expectUncertain;
}

class ScanEvaluationReport {
  const ScanEvaluationReport({
    required this.totalSamples,
    required this.exactNameCorrect,
    required this.top3NameCorrect,
    required this.strengthTotal,
    required this.strengthCorrect,
    required this.frequencyTotal,
    required this.frequencyCorrect,
    required this.durationTotal,
    required this.durationCorrect,
    required this.uncertainCount,
    required this.wrongMarkedLooksRightCount,
  });

  final int totalSamples;
  final int exactNameCorrect;
  final int top3NameCorrect;
  final int strengthTotal;
  final int strengthCorrect;
  final int frequencyTotal;
  final int frequencyCorrect;
  final int durationTotal;
  final int durationCorrect;
  final int uncertainCount;
  final int wrongMarkedLooksRightCount;

  double get exactNameRate =>
      totalSamples == 0 ? 0.0 : exactNameCorrect / totalSamples;
  double get top3NameRate =>
      totalSamples == 0 ? 0.0 : top3NameCorrect / totalSamples;
  double get strengthRate =>
      strengthTotal == 0 ? 1.0 : strengthCorrect / strengthTotal;
  double get frequencyRate =>
      frequencyTotal == 0 ? 1.0 : frequencyCorrect / frequencyTotal;
  double get durationRate =>
      durationTotal == 0 ? 1.0 : durationCorrect / durationTotal;
  double get uncertainRate =>
      totalSamples == 0 ? 0.0 : uncertainCount / totalSamples;
  double get falseConfidenceRate =>
      totalSamples == 0 ? 0.0 : wrongMarkedLooksRightCount / totalSamples;

  String toSummaryString() {
    String pct(double v) => '${(v * 100).toStringAsFixed(1)}%';
    return 'Samples=$totalSamples | NameExact=$exactNameCorrect/$totalSamples (${pct(exactNameRate)}) | '
        'Top3=$top3NameCorrect/$totalSamples (${pct(top3NameRate)}) | '
        'Strength=$strengthCorrect/$strengthTotal (${pct(strengthRate)}) | '
        'Freq=$frequencyCorrect/$frequencyTotal (${pct(frequencyRate)}) | '
        'Duration=$durationCorrect/$durationTotal (${pct(durationRate)}) | '
        'Uncertain=$uncertainCount/$totalSamples (${pct(uncertainRate)}) | '
        'WrongAsLooksRight=$wrongMarkedLooksRightCount/$totalSamples (${pct(falseConfidenceRate)})';
  }
}

/// Evaluates Scan v2 parsing & fuzzy matching against a labelled fixture set
/// and computes honest per-field metrics required by Spec §3.28.
class ScanEvaluator {
  const ScanEvaluator._();

  static ScanEvaluationReport evaluate(
    List<ScanEvalSample> samples, {
    required List<IndianMedicineEntry> catalog,
  }) {
    int exactName = 0;
    int top3Name = 0;
    int strengthTotal = 0;
    int strengthCorrect = 0;
    int freqTotal = 0;
    int freqCorrect = 0;
    int durTotal = 0;
    int durCorrect = 0;
    int uncertain = 0;
    int wrongLooksRight = 0;

    for (final ScanEvalSample sample in samples) {
      final List<ScannedMedicineCandidate> parsed =
          PrescriptionParser.parseOcrText(
            sample.ocrText,
            catalogEntries: catalog,
          );
      final ScannedMedicineCandidate? cand = parsed.isEmpty
          ? null
          : parsed.first;
      final String expectedLower = sample.expectedNamePart.toLowerCase();

      final bool isExact =
          cand != null && cand.name.toLowerCase().contains(expectedLower);
      final bool isTop3 =
          isExact ||
          (cand != null &&
              cand.candidateNames.any(
                (String c) => c.toLowerCase().contains(expectedLower),
              ));
      if (isExact) exactName++;
      if (isTop3) top3Name++;

      if (cand == null ||
          cand.status == ScanLineStatus.checkThis ||
          cand.status == ScanLineStatus.couldntRead) {
        uncertain++;
      }

      if (cand != null &&
          cand.status == ScanLineStatus.looksRight &&
          (!isExact || sample.expectUncertain)) {
        wrongLooksRight++;
      }

      if (sample.expectedStrength != null) {
        strengthTotal++;
        if (cand != null &&
            cand.strength.toLowerCase() ==
                sample.expectedStrength!.toLowerCase()) {
          strengthCorrect++;
        }
      }
      if (sample.expectedTimesCount != null || sample.expectedAsNeeded) {
        freqTotal++;
        if (cand != null &&
            ((sample.expectedAsNeeded && cand.isAsNeeded) ||
                (!sample.expectedAsNeeded &&
                    !cand.isAsNeeded &&
                    cand.timesHm.length == sample.expectedTimesCount))) {
          freqCorrect++;
        }
      }
      if (sample.expectedCourseDays != null) {
        durTotal++;
        if (cand != null && cand.courseDays == sample.expectedCourseDays) {
          durCorrect++;
        }
      }
    }

    return ScanEvaluationReport(
      totalSamples: samples.length,
      exactNameCorrect: exactName,
      top3NameCorrect: top3Name,
      strengthTotal: strengthTotal,
      strengthCorrect: strengthCorrect,
      frequencyTotal: freqTotal,
      frequencyCorrect: freqCorrect,
      durationTotal: durTotal,
      durationCorrect: durCorrect,
      uncertainCount: uncertain,
      wrongMarkedLooksRightCount: wrongLooksRight,
    );
  }
}
