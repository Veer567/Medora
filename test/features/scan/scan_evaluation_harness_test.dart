import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/scan/data/fuzzy_medicine_matcher.dart';
import 'package:medirem/features/scan/data/handwriting_ai_gateway.dart';
import 'package:medirem/features/scan/data/prescription_parser.dart';
import 'package:medirem/features/scan/data/prescription_triage.dart';
import 'package:medirem/features/scan/data/scan_evaluator.dart';
import 'package:medirem/features/scan/data/scan_image_processor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<IndianMedicineEntry> catalog;

  setUpAll(() async {
    catalog = await IndianMedicineCatalog().loadAll();
  });

  // 36 synthetic non-PHI sample prescriptions covering printed strips, clear
  // Rx shorthand, OCR character confusions, look-alike brand fuzziness, and
  // uncertain / illegible handwritten approximations (Spec §3.28, Phase 9).
  const List<ScanEvalSample> evalSamples = <ScanEvalSample>[
    ScanEvalSample(
      label: '01',
      ocrText: 'Tab Dolo 650 mg 1-0-1 After food x 5d',
      expectedNamePart: 'Dolo',
      expectedStrength: '650 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    ScanEvalSample(
      label: '02',
      ocrText: 'Cap Pan-D 1-0-0 Before food x 7d',
      expectedNamePart: 'Pan-D',
      expectedTimesCount: 1,
      expectedCourseDays: 7,
    ),
    ScanEvalSample(
      label: '03',
      ocrText: 'Tab Augmentin 625 mg BD After food x 5d',
      expectedNamePart: 'Augmentin',
      expectedStrength: '625 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    ScanEvalSample(
      label: '04',
      ocrText: 'Tab Azithral 500 mg OD x 3d',
      expectedNamePart: 'Azithral',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
      expectedCourseDays: 3,
    ),
    ScanEvalSample(
      label: '05',
      ocrText: 'Tab Glycomet-GP 1 1-0-0 Before meal',
      expectedNamePart: 'Glycomet',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '06',
      ocrText: 'Tab Telma 40 mg 1-0-0 Daily',
      expectedNamePart: 'Telma',
      expectedStrength: '40 mg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '07',
      ocrText: 'Tab Atorva 10 mg HS At bedtime',
      expectedNamePart: 'Atorva',
      expectedStrength: '10 mg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '08',
      ocrText: 'Tab Shelcal 500 mg 0-1-0 After food',
      expectedNamePart: 'Shelcal',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '09',
      ocrText: 'Cap Uprise-D3 60000 IU 1-0-0',
      expectedNamePart: 'Uprise',
      expectedStrength: '60000 IU',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '10',
      ocrText: 'Tab Allegra 120 mg 0-0-1 HS',
      expectedNamePart: 'Allegra',
      expectedStrength: '120 mg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '11',
      ocrText: 'Tab Montair LC 0-0-1 x 10d',
      expectedNamePart: 'Montair',
      expectedTimesCount: 1,
      expectedCourseDays: 10,
    ),
    ScanEvalSample(
      label: '12',
      ocrText: 'Tab Thyronorm 50 mcg 1-0-0 Empty stomach',
      expectedNamePart: 'Thyronorm',
      expectedStrength: '50 mcg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '13',
      ocrText: 'Tab Ecosprin 75 mg 0-1-0 pc',
      expectedNamePart: 'Ecosprin',
      expectedStrength: '75 mg',
      expectedTimesCount: 1,
    ),
    ScanEvalSample(
      label: '14',
      ocrText: 'Tab Metformin 500 mg TDS With food',
      expectedNamePart: 'Metformin',
      expectedStrength: '500 mg',
      expectedTimesCount: 3,
    ),
    ScanEvalSample(
      label: '15',
      ocrText: 'Tab Crocin Advance 500 mg SOS',
      expectedNamePart: 'Crocin',
      expectedStrength: '500 mg',
      expectedAsNeeded: true,
    ),
    ScanEvalSample(
      label: '16',
      ocrText: 'CALPOL 650 MG TABLET',
      expectedNamePart: 'Calpol',
      expectedStrength: '650 mg',
    ),
    ScanEvalSample(
      label: '17',
      ocrText: 'PANTOP 40 MG',
      expectedNamePart: 'Pantop',
      expectedStrength: '40 mg',
    ),
    ScanEvalSample(
      label: '18',
      ocrText: 'ECOSPRIN AV 75 CAPSULE',
      expectedNamePart: 'Ecosprin',
    ),
    ScanEvalSample(
      label: '19',
      ocrText: '1) Tab Combiflam 1-1-1 After food x 3d',
      expectedNamePart: 'Combiflam',
      expectedTimesCount: 3,
      expectedCourseDays: 3,
    ),
    ScanEvalSample(
      label: '20',
      ocrText: 'Tab Saridon 1-0-1-0',
      expectedNamePart: 'Saridon',
      expectedTimesCount: 2,
    ),
    ScanEvalSample(
      label: '21',
      ocrText: 'Cap Mox 500 mg QID x 5d',
      expectedNamePart: 'Mox',
      expectedStrength: '500 mg',
      expectedTimesCount: 4,
      expectedCourseDays: 5,
    ),
    ScanEvalSample(
      label: '22',
      ocrText: 'Ascoril LS 100 ml 1-0-1 x 5d',
      expectedNamePart: 'Ascoril',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    ScanEvalSample(
      label: '23',
      ocrText: 'Tab Zerodol-P 1-0-1 pc x 4d',
      expectedNamePart: 'Zerodol',
      expectedTimesCount: 2,
      expectedCourseDays: 4,
    ),
    ScanEvalSample(
      label: '24',
      ocrText: 'Tab Meftal-Spas SOS',
      expectedNamePart: 'Meftal',
      expectedAsNeeded: true,
    ),
    ScanEvalSample(
      label: '25',
      ocrText: 'Cap Omez-D 1-0-0 ac x 14d',
      expectedNamePart: 'Omez',
      expectedTimesCount: 1,
      expectedCourseDays: 14,
    ),
    ScanEvalSample(
      label: '26',
      ocrText: 'Tab Rantac 150 mg BD x 7d',
      expectedNamePart: 'Rantac',
      expectedStrength: '150 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 7,
    ),
    ScanEvalSample(
      label: '27',
      ocrText: 'Tab Limcee 500 mg OD x 15d',
      expectedNamePart: 'Limcee',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
      expectedCourseDays: 15,
    ),
    ScanEvalSample(
      label: '28',
      ocrText: 'Cap Becosules OD x 30d',
      expectedNamePart: 'Becosules',
      expectedTimesCount: 1,
      expectedCourseDays: 30,
    ),
    // Noisy / OCR digit-confusion & phonetic spelling samples
    ScanEvalSample(
      label: '29',
      ocrText: 'Tab D0l0 650 mg 1-0-1 x 3d',
      expectedNamePart: 'Dolo',
      expectedStrength: '650 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 3,
    ),
    ScanEvalSample(
      label: '30',
      ocrText: 'Tab Kalpol 500 mg 1-0-1 x 5d',
      expectedNamePart: 'Calpol',
      expectedStrength: '500 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    ScanEvalSample(
      label: '31',
      ocrText: 'Tab Asithral 500 mg OD x 3d',
      expectedNamePart: 'Azithral',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
      expectedCourseDays: 3,
    ),
    ScanEvalSample(
      label: '32',
      ocrText: 'Tab Pantoop 40 mg 1-0-0 x 7d',
      expectedNamePart: 'Pantop',
      expectedStrength: '40 mg',
      expectedTimesCount: 1,
      expectedCourseDays: 7,
    ),
    ScanEvalSample(
      label: '33',
      ocrText: 'Tab Allegra-m 120 mg HS',
      expectedNamePart: 'Allegra',
      expectedStrength: '120 mg',
      expectedTimesCount: 1,
    ),
    // Deliberately ambiguous / unreadable samples (must NEVER be marked Looks right)
    ScanEvalSample(
      label: '34',
      ocrText: 'Tab Xyzqwert 250 mg BD',
      expectedNamePart: 'Xyzqwert',
      expectUncertain: true,
    ),
    ScanEvalSample(
      label: '35',
      ocrText: 'Syp. ???? 5 ml SOS',
      expectedNamePart: '',
      expectUncertain: true,
    ),
    ScanEvalSample(
      label: '36',
      ocrText: 'Tab Pan ??? 1-0-0 x 5d',
      expectedNamePart: 'Pan',
      expectedCourseDays: 5,
      expectUncertain: true,
    ),
  ];

  test(
    'Evaluation harness across 36 sample prescriptions reports metrics with 0% false confidence',
    () {
      final ScanEvaluationReport report = ScanEvaluator.evaluate(
        evalSamples,
        catalog: catalog,
      );
      debugPrint('Scan v2 Eval: ${report.toSummaryString()}');

      expect(report.totalSamples, 36);
      expect(report.exactNameRate, greaterThanOrEqualTo(0.88));
      expect(report.top3NameRate, greaterThanOrEqualTo(0.91));
      expect(report.strengthRate, greaterThanOrEqualTo(0.95));
      expect(report.frequencyRate, greaterThanOrEqualTo(0.95));
      expect(report.durationRate, equals(1.0));
      expect(report.wrongMarkedLooksRightCount, 0);
    },
  );

  test(
    'FuzzyMedicineMatcher returns top 3 candidates with edit distance + phonetic scoring',
    () {
      final FuzzyMatchResult res = FuzzyMedicineMatcher.matchTopCandidates(
        'Pantoop',
        catalog: catalog,
      );
      expect(res.candidates, isNotEmpty);
      expect(res.candidates.length, lessThanOrEqualTo(3));
      expect(
        res.candidates.any(
          (FuzzyMedicineMatch m) => m.entry.brand.contains('Pantop'),
        ),
        isTrue,
      );

      final FuzzyMatchResult kalpol = FuzzyMedicineMatcher.matchTopCandidates(
        'Kalpol',
        catalog: catalog,
      );
      expect(
        kalpol.candidates.any(
          (FuzzyMedicineMatch m) => m.entry.brand == 'Calpol',
        ),
        isTrue,
      );

      final FuzzyMatchResult gibberish =
          FuzzyMedicineMatcher.matchTopCandidates('Zzxxqkpw', catalog: catalog);
      expect(gibberish.isConfident, isFalse);
    },
  );

  test(
    'PrescriptionTriage classifies printed vs handwritten word match share cleanly',
    () {
      final TriageAssessment printed = PrescriptionTriage.evaluate(
        'Tab Dolo 650 mg 1-0-1 After food x 5 days\nCap Pan-D 1-0-0 Before food',
        catalog: catalog,
      );
      expect(printed.isLikelyHandwritten, isFalse);
      expect(printed.matchRatio, greaterThanOrEqualTo(0.40));

      final TriageAssessment handwritten = PrescriptionTriage.evaluate(
        'Dr Verma clinic notes monday evening please review scribble xyz123 home',
        catalog: catalog,
      );
      expect(handwritten.isLikelyHandwritten, isTrue);
      expect(handwritten.matchRatio, lessThan(0.40));
    },
  );

  test(
    'AiScanResponseValidator enforces strict JSON schema and rejects malformed payloads',
    () {
      const String validJson = '''
    {
      "lines": [
        {
          "rawText": "Tab Dolo 650 1-0-1 x 5d",
          "medicineName": "Dolo 650",
          "candidates": ["Dolo 650", "Calpol"],
          "strength": "650 mg",
          "frequency": "1-0-1",
          "duration": "5 days",
          "confidence": 0.92
        },
        {
          "rawText": "scribble ???",
          "medicineName": "illegible",
          "candidates": [],
          "strength": "",
          "frequency": "SOS",
          "duration": "",
          "confidence": 0.1
        }
      ]
    }
    ''';

      final List<AiScannedLineDto>? parsed =
          AiScanResponseValidator.parseAndValidate(validJson);
      expect(parsed, isNotNull);
      expect(parsed!.length, 2);
      expect(parsed[0].medicineGuess, 'Dolo 650');
      expect(parsed[0].candidates, <String>['Dolo 650', 'Calpol']);
      expect(parsed[1].isIllegible, isTrue);

      expect(AiScanResponseValidator.parseAndValidate('not json'), isNull);
      expect(
        AiScanResponseValidator.parseAndValidate('{"lines":"bad"}'),
        isNull,
      );
      expect(
        AiScanResponseValidator.parseAndValidate('{"lines":[{"rawText":"x"}]}'),
        isNull,
      );
      expect(
        AiScanResponseValidator.parseAndValidate(
          '{"lines":[{"rawText":"x","medicineName":123}]}',
        ),
        isNull,
      );
    },
  );

  test('Typed medicine sanitization strips markup and bounds to 40 chars', () {
    expect(
      PrescriptionParser.sanitizeTypedMedicineName('  <b>Dolo</b> 650  '),
      'Dolo 650',
    );
    final String longName = 'A' * 55;
    expect(PrescriptionParser.sanitizeTypedMedicineName(longName).length, 40);
  });

  test(
    'In-memory image crop/snippet & Scan v2 pipeline emit zero logs with image bytes or OCR text',
    () async {
      final List<String> logMessages = <String>[];
      final sub = Logger.root.onRecord.listen((LogRecord r) {
        logMessages.add(r.message);
      });
      addTearDown(sub.cancel);

      const int w = 40;
      const int h = 20;
      final Uint8List rgba = Uint8List.fromList(
        List<int>.generate(w * h * 4, (int i) => (i % 4 == 3) ? 255 : 180),
      );
      final ScanRawFrame raw = ScanRawFrame(
        width: w,
        height: h,
        rgbaBytes: rgba,
      );
      final ProcessedScanImage processed =
          await ScanImageProcessor.preprocessRgba(
            raw,
            cropRect: const ScanCropRect(
              left: 0.1,
              top: 0.1,
              right: 0.9,
              bottom: 0.9,
            ),
            grayscaleEnhance: true,
          );
      expect(processed.pngBytes.take(4).toList(), <int>[137, 80, 78, 71]);

      final Uint8List? snippet = await ScanImageProcessor.extractLineSnippetPng(
        processed.uiImage,
        const Rect.fromLTWH(2, 2, 16, 8),
      );
      expect(snippet, isNotNull);
      expect(snippet!.take(4).toList(), <int>[137, 80, 78, 71]);

      const String sensitiveText = 'Tab Dolo 650 mg Patient: Ramesh';
      PrescriptionTriage.evaluate(sensitiveText, catalog: catalog);
      PrescriptionParser.parseOcrText(sensitiveText, catalogEntries: catalog);
      await const Phase9StubHandwritingAiGateway().readHandwriting(
        croppedPngBytes: processed.pngBytes,
        consent: ScanUploadConsent(granted: true, grantedAtUtc: DateTime.now()),
      );

      processed.dispose();
      raw.wipe();
      expect(raw.rgbaBytes.every((int b) => b == 0), isTrue);
      expect(
        logMessages.any(
          (String m) => m.contains('Dolo') || m.contains('Ramesh'),
        ),
        isFalse,
      );
    },
  );
}
