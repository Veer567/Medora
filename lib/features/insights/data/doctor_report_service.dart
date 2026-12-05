import 'dart:typed_data';

import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/formatting/time_formatter.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/slot_calculator.dart';
import '../../today/application/today_view_model.dart'
    show DoseDisplayStatus, formatAmount, unitLabel;
import '../application/insights_view_model.dart';

/// Abstraction around the OS share sheet so tests can capture the generated
/// PDF bytes cleanly without invoking platform channels.
abstract class PdfShareGateway {
  Future<void> sharePdf({required Uint8List bytes, required String filename});
}

class PrintingPdfShareGateway implements PdfShareGateway {
  const PrintingPdfShareGateway();

  @override
  Future<void> sharePdf({
    required Uint8List bytes,
    required String filename,
  }) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}

final pdfShareGatewayProvider = Provider<PdfShareGateway>(
  (Ref ref) => const PrintingPdfShareGateway(),
);

class _ReportFonts {
  const _ReportFonts({
    required this.body,
    required this.bodyBold,
    required this.heading,
    required this.isUnicode,
  });

  final pw.Font body;
  final pw.Font bodyBold;
  final pw.Font heading;
  final bool isUnicode;
}

/// On-device 30-day doctor adherence report generator (MEDIREM_SPEC.md §3.4,
/// §3.16, §3.19, §3.21). Never makes network calls or uploads health data.
class DoctorReportService {
  static const String disclaimerText =
      "MediRem is a reminder tool. It doesn't give medical advice, doesn't "
      'diagnose anything and never tells you what dose to take. Always follow '
      "your doctor's or pharmacist's instructions.";

  Future<_ReportFonts> _loadFonts() async {
    try {
      final ByteData regularData = await rootBundle.load(
        'assets/fonts/DM_Sans/DMSans-Regular.ttf',
      );
      final ByteData boldData = await rootBundle.load(
        'assets/fonts/DM_Sans/DMSans-Bold.ttf',
      );
      final ByteData headingData = await rootBundle.load(
        'assets/fonts/Fraunces/Fraunces_72pt-Bold.ttf',
      );
      return _ReportFonts(
        body: pw.Font.ttf(regularData),
        bodyBold: pw.Font.ttf(boldData),
        heading: pw.Font.ttf(headingData),
        isUnicode: true,
      );
    } catch (_) {
      return _ReportFonts(
        body: pw.Font.helvetica(),
        bodyBold: pw.Font.helveticaBold(),
        heading: pw.Font.helveticaBold(),
        isUnicode: false,
      );
    }
  }

  /// Generates a 30-day adherence PDF on-device and returns its bytes.
  Future<Uint8List> buildPdfBytes({
    required Person person,
    required List<Medicine> medicines,
    required InsightsSummaryVm summary,
    required DateTime now,
    TimeFormatPreference timePreference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) async {
    final _ReportFonts fonts = await _loadFonts();
    final pw.Document doc = pw.Document(
      title: 'MediRem 30-Day Adherence Report',
      author: 'MediRem (On-Device)',
    );

    final DateTime windowStart = summary.window30Days.isNotEmpty
        ? summary.window30Days.first.logicalDate
        : now.subtract(const Duration(days: 29));
    final DateTime windowEnd = summary.window30Days.isNotEmpty
        ? summary.window30Days.last.logicalDate
        : now;

    final String dateRange =
        '${TimeFormatter.formatShortDate(windowStart)} - '
        '${TimeFormatter.formatShortDate(windowEnd)}';
    final String generatedLabel =
        '${TimeFormatter.formatShortDate(now)}, '
        '${TimeFormatter.formatTime(now, preference: timePreference, systemUses24Hour: systemUses24Hour)}';

    final List<Medicine> reportMeds = medicines
        .where((Medicine m) => m.status != 'archived')
        .toList(growable: false);

    // Flatten 30-day log rows newest-first for clinical readability.
    final List<({String dateLabel, InsightDoseItem item})> logRows =
        <({String dateLabel, InsightDoseItem item})>[];
    for (int d = summary.window30Days.length - 1; d >= 0; d--) {
      final InsightDayVm day = summary.window30Days[d];
      final String dayLabel = TimeFormatter.formatShortWeekdayDate(
        day.logicalDate,
      );
      for (final List<InsightDoseItem> slotItems in day.slotDoses) {
        for (final InsightDoseItem item in slotItems) {
          logRows.add((dateLabel: dayLabel, item: item));
        }
      }
    }

    const PdfColor ink = PdfColor.fromInt(0xFF1A1A18);
    const PdfColor mute = PdfColor.fromInt(0xFF6B685E);
    const PdfColor line = PdfColor.fromInt(0xFFDDD8CB);
    const PdfColor bgCard = PdfColor.fromInt(0xFFFBF9F3);
    const PdfColor missColor = PdfColor.fromInt(0xFFB4233F);
    const PdfColor okColor = PdfColor.fromInt(0xFF2F7D4F);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: pw.ThemeData.withFont(base: fonts.body, bold: fonts.bodyBold),
        footer: (pw.Context ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: line, width: 0.7)),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: <pw.Widget>[
              pw.Expanded(
                child: pw.Text(
                  disclaimerText,
                  style: pw.TextStyle(
                    font: fonts.body,
                    fontSize: 8.5,
                    color: mute,
                  ),
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: pw.TextStyle(
                  font: fonts.body,
                  fontSize: 8.5,
                  color: mute,
                ),
              ),
            ],
          ),
        ),
        build: (pw.Context ctx) => <pw.Widget>[
          pw.Text(
            fonts.isUnicode
                ? 'MediRem · 30-Day Adherence Report'
                : 'MediRem - 30-Day Adherence Report',
            style: pw.TextStyle(font: fonts.heading, fontSize: 20, color: ink),
          ),
          pw.SizedBox(height: 6),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: <pw.Widget>[
              pw.Text(
                'Patient: ${person.name}',
                style: pw.TextStyle(
                  font: fonts.bodyBold,
                  fontSize: 12,
                  color: ink,
                ),
              ),
              pw.Text(
                'Period: $dateRange  |  Generated $generatedLabel',
                style: pw.TextStyle(
                  font: fonts.body,
                  fontSize: 10,
                  color: mute,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: bgCard,
              border: pw.Border.all(color: line, width: 1),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: <pw.Widget>[
                _statCol(
                  fonts,
                  value: '${summary.dayStreak}',
                  label: 'Day streak',
                  color: ink,
                ),
                _statCol(
                  fonts,
                  value: '${summary.takenPercent}%',
                  label: 'Doses taken',
                  color: okColor,
                ),
                _statCol(
                  fonts,
                  value: '${summary.takenCount}',
                  label: 'Taken count',
                  color: ink,
                ),
                _statCol(
                  fonts,
                  value: '${summary.missedCount}',
                  label: 'Missed',
                  color: missColor,
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Medicines (${reportMeds.length})',
            style: pw.TextStyle(font: fonts.bodyBold, fontSize: 13, color: ink),
          ),
          pw.SizedBox(height: 6),
          if (reportMeds.isEmpty)
            pw.Text(
              'No medicines recorded.',
              style: pw.TextStyle(font: fonts.body, fontSize: 10, color: mute),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: line, width: 0.7),
              headerStyle: pw.TextStyle(
                font: fonts.bodyBold,
                fontSize: 9.5,
                color: ink,
              ),
              cellStyle: pw.TextStyle(
                font: fonts.body,
                fontSize: 9.5,
                color: ink,
              ),
              headerDecoration: const pw.BoxDecoration(color: bgCard),
              headers: const <String>[
                'Medicine',
                'Generic',
                'Dose',
                'Status',
                'Notes',
              ],
              data: reportMeds
                  .map(
                    (Medicine m) => <String>[
                      '${m.name} ${m.strength}'.trim(),
                      m.genericName,
                      '${formatAmount(m.doseAmount)} ${unitLabel(m.doseAmount, m.unit)}',
                      m.isAsNeeded ? '${m.status} (as needed)' : m.status,
                      m.instructions.trim().isEmpty
                          ? '-'
                          : m.instructions.trim(),
                    ],
                  )
                  .toList(),
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Dose Log (Last 30 Days)',
            style: pw.TextStyle(font: fonts.bodyBold, fontSize: 13, color: ink),
          ),
          pw.SizedBox(height: 6),
          if (logRows.isEmpty)
            pw.Text(
              'No dose entries recorded during this 30-day window.',
              style: pw.TextStyle(font: fonts.body, fontSize: 10, color: mute),
            )
          else
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: line, width: 0.7),
              headerStyle: pw.TextStyle(
                font: fonts.bodyBold,
                fontSize: 9,
                color: ink,
              ),
              cellStyle: pw.TextStyle(
                font: fonts.body,
                fontSize: 9,
                color: ink,
              ),
              headerDecoration: const pw.BoxDecoration(color: bgCard),
              headers: const <String>[
                'Date',
                'Medicine',
                'Planned',
                'Taken',
                'Status',
              ],
              data: logRows.map((row) {
                final InsightDoseItem item = row.item;
                final String plannedLabel = TimeFormatter.formatTime(
                  item.dose.plannedAt,
                  preference: timePreference,
                  systemUses24Hour: systemUses24Hour,
                );
                final String takenLabel = item.dose.takenAt == null
                    ? '-'
                    : TimeFormatter.formatTime(
                        item.dose.takenAt!,
                        preference: timePreference,
                        systemUses24Hour: systemUses24Hour,
                      );
                final String statusText = _statusTextForPdf(item);
                return <String>[
                  row.dateLabel,
                  '${item.medicine.name} ${item.medicine.strength}'.trim(),
                  plannedLabel,
                  takenLabel,
                  statusText,
                ];
              }).toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  String _statusTextForPdf(InsightDoseItem item) {
    final bool edited = item.dose.isEdited;
    switch (item.effectiveStatus) {
      case DoseDisplayStatus.taken:
        final List<String> tags = <String>[];
        if (item.lateMinutes != null) {
          tags.add('${item.lateMinutes} min late');
        }
        if (edited) {
          tags.add('edited');
        }
        return tags.isEmpty ? 'Taken' : 'Taken (${tags.join(', ')})';
      case DoseDisplayStatus.missed:
        return 'Missed';
      case DoseDisplayStatus.skipped:
        return 'Skipped';
      case DoseDisplayStatus.pending:
        return 'Pending';
    }
  }

  pw.Widget _statCol(
    _ReportFonts fonts, {
    required String value,
    required String label,
    required PdfColor color,
  }) {
    return pw.Column(
      children: <pw.Widget>[
        pw.Text(
          value,
          style: pw.TextStyle(font: fonts.bodyBold, fontSize: 16, color: color),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          label,
          style: pw.TextStyle(
            font: fonts.body,
            fontSize: 9.5,
            color: const PdfColor.fromInt(0xFF6B685E),
          ),
        ),
      ],
    );
  }

  /// Generates and opens the OS share sheet for the 30-day PDF report.
  Future<void> exportAndShare({
    required PdfShareGateway gateway,
    required Person person,
    required List<Medicine> medicines,
    required InsightsSummaryVm summary,
    required DateTime now,
    TimeFormatPreference timePreference = TimeFormatPreference.system,
    bool systemUses24Hour = false,
  }) async {
    final Uint8List bytes = await buildPdfBytes(
      person: person,
      medicines: medicines,
      summary: summary,
      now: now,
      timePreference: timePreference,
      systemUses24Hour: systemUses24Hour,
    );
    final String slug = person.name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final String dateKey = SlotCalculator.formatDateKey(now);
    final String filename =
        'medirem-report-${slug.isEmpty ? 'tray' : slug}-$dateKey.pdf';
    await gateway.sharePdf(bytes: bytes, filename: filename);
  }
}
