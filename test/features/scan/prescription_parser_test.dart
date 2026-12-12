import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/widgets/pill_view.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/features/medicines/data/indian_medicine_catalog.dart';
import 'package:medirem/features/scan/data/prescription_parser.dart';

class _SampleCase {
  const _SampleCase({
    required this.label,
    required this.ocrText,
    required this.expectedNamePart,
    this.expectedStrength,
    this.expectedTimesCount,
    this.expectedAsNeeded = false,
    this.expectedCourseDays,
  });

  final String label;
  final String ocrText;
  final String expectedNamePart;
  final String? expectedStrength;
  final int? expectedTimesCount;
  final bool expectedAsNeeded;
  final int? expectedCourseDays;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<IndianMedicineEntry> catalog;

  setUpAll(() async {
    catalog = await IndianMedicineCatalog().loadAll();
  });

  const List<_SampleCase> samples = <_SampleCase>[
    _SampleCase(
      label: '01 Printed Dolo 650 1-0-1 5d',
      ocrText: 'Tab Dolo 650 mg  1-0-1  After food x 5 days',
      expectedNamePart: 'Dolo',
      expectedStrength: '650 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    _SampleCase(
      label: '02 Printed Pan-D 1-0-0',
      ocrText: 'Cap Pan-D  1-0-0  Before breakfast x 7 days',
      expectedNamePart: 'Pan-D',
      expectedTimesCount: 1,
      expectedCourseDays: 7,
    ),
    _SampleCase(
      label: '03 Printed Augmentin 625 BD',
      ocrText: 'Tab Augmentin 625 mg  BD  After meals x 5 days',
      expectedNamePart: 'Augmentin',
      expectedStrength: '625 mg',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
    _SampleCase(
      label: '04 Printed Azithral 500 OD',
      ocrText: 'Tab Azithral 500 mg  OD x 3 days',
      expectedNamePart: 'Azithral',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
      expectedCourseDays: 3,
    ),
    _SampleCase(
      label: '05 Printed Glycomet-GP 1',
      ocrText: 'Tab Glycomet-GP 1  1-0-0  Before breakfast',
      expectedNamePart: 'Glycomet',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '06 Printed Telma 40',
      ocrText: 'Tab Telma 40 mg  1-0-0  Daily',
      expectedNamePart: 'Telma',
      expectedStrength: '40 mg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '07 Printed Atorva 10 HS',
      ocrText: 'Tab Atorva 10 mg  HS  At bedtime',
      expectedNamePart: 'Atorva',
      expectedStrength: '10 mg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '08 Printed Shelcal 500',
      ocrText: 'Tab Shelcal 500 mg  0-1-0  After lunch',
      expectedNamePart: 'Shelcal',
      expectedStrength: '500 mg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '09 Printed Uprise-D3 60K',
      ocrText: 'Cap Uprise-D3 60000 IU  1-0-0',
      expectedNamePart: 'Uprise',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '10 Printed Allegra 120',
      ocrText: 'Tab Allegra 120 mg  0-0-1  At night',
      expectedNamePart: 'Allegra',
      expectedStrength: '120 mg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '11 Printed Montair LC',
      ocrText: 'Tab Montair LC  0-0-1  x 10 days',
      expectedNamePart: 'Montair',
      expectedTimesCount: 1,
      expectedCourseDays: 10,
    ),
    _SampleCase(
      label: '12 Printed Thyronorm 50 mcg',
      ocrText: 'Tab Thyronorm 50 mcg  1-0-0  Empty stomach',
      expectedNamePart: 'Thyronorm',
      expectedStrength: '50 mcg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '13 Printed Ecosprin 75',
      ocrText: 'Tab Ecosprin 75 mg  0-1-0  After lunch',
      expectedNamePart: 'Ecosprin',
      expectedStrength: '75 mg',
      expectedTimesCount: 1,
    ),
    _SampleCase(
      label: '14 Printed Metformin 500 TDS',
      ocrText: 'Tab Metformin 500 mg  TDS  With food',
      expectedNamePart: 'Metformin',
      expectedStrength: '500 mg',
      expectedTimesCount: 3,
    ),
    _SampleCase(
      label: '15 Printed Crocin Advance SOS',
      ocrText: 'Tab Crocin Advance 500 mg  SOS',
      expectedNamePart: 'Crocin',
      expectedStrength: '500 mg',
      expectedAsNeeded: true,
    ),
    _SampleCase(
      label: '16 Blister strip OCR (Calpol 650)',
      ocrText:
          'CALPOL 650 MG TABLET IP\nParacetamol 650 mg\nBATCH NO A123 EXP 08/27',
      expectedNamePart: 'Calpol',
      expectedStrength: '650 mg',
    ),
    _SampleCase(
      label: '17 Blister strip OCR (Pantop 40)',
      ocrText: 'PANTOP 40\nPantoprazole 40 mg\nMFG LIC 12345',
      expectedNamePart: 'Pantop',
      expectedStrength: '40 mg',
    ),
    _SampleCase(
      label: '18 Blister strip OCR (Ecosprin AV 75)',
      ocrText: 'ECOSPRIN AV 75 CAPSULE\nMRP RS 55.00',
      expectedNamePart: 'Ecosprin',
    ),
    _SampleCase(
      label: '19 Numbered Rx with 1-1-1',
      ocrText: '1) Tab Combiflam  1-1-1  After food x 3 days',
      expectedNamePart: 'Combiflam',
      expectedTimesCount: 3,
      expectedCourseDays: 3,
    ),
    _SampleCase(
      label: '20 4-slot pattern 1-0-1-0',
      ocrText: 'Tab Saridon  1-0-1-0',
      expectedNamePart: 'Saridon',
      expectedTimesCount: 2,
    ),
    _SampleCase(
      label: '21 QID antibiotic',
      ocrText: 'Cap Mox 500 mg  QID  x 5 days',
      expectedNamePart: 'Mox',
      expectedStrength: '500 mg',
      expectedTimesCount: 4,
      expectedCourseDays: 5,
    ),
    _SampleCase(
      label: '22 Ascoril LS syrup/tab',
      ocrText: 'Ascoril LS 100 ml  1-0-1  x 5 days',
      expectedNamePart: 'Ascoril',
      expectedTimesCount: 2,
      expectedCourseDays: 5,
    ),
  ];

  test('parses 22 Indian prescription & strip samples with high accuracy', () {
    expect(catalog.length, greaterThanOrEqualTo(100));

    int nameMatched = 0;
    int strengthMatched = 0;
    int strengthTotal = 0;
    int scheduleMatched = 0;
    int scheduleTotal = 0;
    int daysMatched = 0;
    int daysTotal = 0;

    for (final _SampleCase s in samples) {
      final List<ScannedMedicineCandidate> res =
          PrescriptionParser.parseOcrText(s.ocrText, catalogEntries: catalog);
      final bool hasName =
          res.isNotEmpty &&
          res.first.name.toLowerCase().contains(
            s.expectedNamePart.toLowerCase(),
          );
      if (hasName) nameMatched++;

      if (s.expectedStrength != null) {
        strengthTotal++;
        if (res.isNotEmpty &&
            res.first.strength.toLowerCase() ==
                s.expectedStrength!.toLowerCase()) {
          strengthMatched++;
        }
      }

      if (s.expectedTimesCount != null || s.expectedAsNeeded) {
        scheduleTotal++;
        if (res.isNotEmpty &&
            ((s.expectedAsNeeded && res.first.isAsNeeded) ||
                (!s.expectedAsNeeded &&
                    !res.first.isAsNeeded &&
                    res.first.timesHm.length == s.expectedTimesCount))) {
          scheduleMatched++;
        }
      }

      if (s.expectedCourseDays != null) {
        daysTotal++;
        if (res.isNotEmpty && res.first.courseDays == s.expectedCourseDays) {
          daysMatched++;
        }
      }
    }

    debugPrint(
      'OCR Benchmark (${samples.length} samples): '
      'name=$nameMatched/${samples.length}, '
      'strength=$strengthMatched/$strengthTotal, '
      'schedule=$scheduleMatched/$scheduleTotal, '
      'courseDays=$daysMatched/$daysTotal',
    );

    expect(nameMatched, greaterThanOrEqualTo(20));
    expect(strengthMatched, greaterThanOrEqualTo(11));
    expect(scheduleMatched, greaterThanOrEqualTo(17));
    expect(daysMatched, equals(daysTotal));
  });

  test('detects multi-line prescription and filters clinic headers/noise', () {
    const String rx = '''
Dr. A. Sharma MBBS, MD
City Care Clinic, Pune
Date: 06/12/2026
Rx
1. Tab Dolo 650 mg  1-0-1  After food x 5 days
2. Cap Pan-D  1-0-0  Before breakfast x 7 days
3. Tab Augmentin 625 mg  1-0-1  x 5 days
Next follow up after 7 days
''';
    final List<ScannedMedicineCandidate> parsed =
        PrescriptionParser.parseOcrText(rx, catalogEntries: catalog);
    expect(parsed.length, 3);
    expect(parsed[0].name, contains('Dolo'));
    expect(parsed[0].instructions, 'After food');
    expect(parsed[1].name, contains('Pan-D'));
    expect(parsed[1].instructions, 'Before food');
    expect(parsed[1].shape, PillShape.capsule);
    expect(parsed[2].name, contains('Augmentin'));
  });

  test('marks unknown noisy OCR line as uncertain and never pre-checked', () {
    final List<ScannedMedicineCandidate> parsed =
        PrescriptionParser.parseOcrText(
          'Tab Xyzqwert 123\nSyp. ??? 5 ml SOS',
          catalogEntries: catalog,
        );
    expect(parsed, hasLength(2));
    expect(parsed[0].status, ScanLineStatus.checkThis);
    expect(parsed[0].needsReview, isTrue);
    expect(parsed[0].selected, isFalse);
    expect(parsed[1].status, ScanLineStatus.couldntRead);
    expect(parsed[1].candidateNames, isEmpty);
    expect(parsed[1].selected, isFalse);
  });

  test(
    'detects duplicate active ingredients in scanned batch & active meds',
    () {
      final List<ScannedMedicineCandidate> candidates =
          PrescriptionParser.parseOcrText(
            'Tab Dolo 650 mg 1-0-1\nTab Crocin Advance 500 mg SOS',
            catalogEntries: catalog,
          );
      final List<DuplicateIngredientWarning> warnings =
          PrescriptionParser.detectDuplicateIngredients(
            candidates: candidates,
            activeMedicines: const <Medicine>[],
            catalogEntries: catalog,
          );
      expect(warnings, isNotEmpty);
      expect(warnings.first.ingredient.toLowerCase(), contains('paracetamol'));
      expect(
        warnings.first.message.toLowerCase(),
        contains('check with your doctor or pharmacist'),
      );
    },
  );
}
