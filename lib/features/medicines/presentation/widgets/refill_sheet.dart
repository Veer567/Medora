import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../../data/repositories/medicine_repository.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../pharmacies/presentation/widgets/pharmacy_sheet.dart';
import '../../../today/application/today_providers.dart';
import '../../../today/application/today_view_model.dart';

/// Refill sheet per Spec §3.7 & §3.23. Reuses [NearbyPharmaciesSection].
Future<void> showRefillSheet(
  BuildContext context,
  WidgetRef ref, {
  required Medicine medicine,
  required List<Schedule> schedules,
  UserSetting? settings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) => _RefillSheetBody(
      ref: ref,
      medicine: medicine,
      schedules: schedules,
      settings: settings,
    ),
  );
}

class _RefillSheetBody extends StatefulWidget {
  const _RefillSheetBody({
    required this.ref,
    required this.medicine,
    required this.schedules,
    this.settings,
  });

  final WidgetRef ref;
  final Medicine medicine;
  final List<Schedule> schedules;
  final UserSetting? settings;

  @override
  State<_RefillSheetBody> createState() => _RefillSheetBodyState();
}

class _RefillSheetBodyState extends State<_RefillSheetBody> {
  int _addCount = 30;
  bool _busy = false;

  Future<void> _recordRefill() async {
    if (_busy) return;
    setState(() => _busy = true);
    final DateTime now = widget.ref.read(clockProvider)();
    await widget.ref
        .read(medicineLifecycleServiceProvider)
        .recordRefill(widget.medicine.id, _addCount.toDouble(), now: now);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text('${widget.medicine.name} restocked (+$_addCount)'),
        ),
      );
  }

  Future<void> _remindTomorrow() async {
    if (_busy) return;
    setState(() => _busy = true);
    final DateTime now = widget.ref.read(clockProvider)();
    await widget.ref
        .read(medicineLifecycleServiceProvider)
        .snoozeRefillTomorrow(widget.medicine.id, now: now);

    final String hm = widget.settings?.refillAlertTime ?? '09:00';
    final int mins = SlotCalculator.parseHmToMinutes(hm) ?? 540;
    final DateTime sampleTime = DateTime(
      now.year,
      now.month,
      now.day,
      mins ~/ 60,
      mins % 60,
    );
    final TimeFormatPreference tf = TimeFormatPreference.fromStorage(
      widget.settings?.timeFormat,
    );
    final bool sys24 = mounted
        ? MediaQuery.alwaysUse24HourFormatOf(context)
        : false;
    final String formatted = TimeFormatter.formatTime(
      sampleTime,
      preference: tf,
      systemUses24Hour: sys24,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text('I\'ll remind you tomorrow at $formatted')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final Medicine med = widget.medicine;
    final int? daysLeft = MedicineRepository.computeDaysLeft(
      med,
      widget.schedules,
    );
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    final String stockLine;
    if (med.stockCount <= 0) {
      stockLine = 'You\'ve run out.';
    } else {
      final String countStr = formatAmount(med.stockCount);
      final String u = unitLabel(med.stockCount == 1 ? 1 : 2, med.unit);
      stockLine = daysLeft == null
          ? '$countStr $u left'
          : '$countStr $u left, about $daysLeft ${daysLeft == 1 ? 'day' : 'days'}';
    }

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 560),
        decoration: BoxDecoration(
          color: tokens.bg,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.radiusCard + 4),
          ),
          border: Border.all(color: tokens.line, width: tokens.borderWidth),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Refill ${med.name}',
                style: AppTypography.serifHeader(tokens),
              ),
              const SizedBox(height: 4),
              Text(stockLine, style: AppTypography.body(tokens)),
              NearbyPharmaciesSection(settings: widget.settings),
              const SizedBox(height: 8),
              Text('ALREADY GOT MORE?', style: AppTypography.micro(tokens)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tokens.card,
                  borderRadius: BorderRadius.circular(tokens.radiusCard),
                  border: Border.all(
                    color: tokens.line,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${unitLabel(2, med.unit)} you added',
                            style: AppTypography.body(tokens),
                          ),
                        ),
                        _stepperButton(
                          context,
                          label: 'Fewer',
                          text: '−',
                          onTap: _addCount > 5
                              ? () => setState(() => _addCount -= 5)
                              : null,
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '$_addCount',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodyBold(tokens),
                          ),
                        ),
                        _stepperButton(
                          context,
                          label: 'More',
                          text: '+',
                          onTap: _addCount < 500
                              ? () => setState(() => _addCount += 5)
                              : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        AppButton(
                          text: 'I refilled',
                          onPressed: _busy ? null : _recordRefill,
                        ),
                        AppButton(
                          text: 'Remind me tomorrow',
                          variant: AppButtonVariant.soft,
                          onPressed: _busy ? null : _remindTomorrow,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'Close',
                variant: AppButtonVariant.soft,
                isFullWidth: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepperButton(
    BuildContext context, {
    required String label,
    required String text,
    VoidCallback? onTap,
  }) {
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusButton),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.bg,
            borderRadius: BorderRadius.circular(tokens.radiusButton),
            border: Border.all(color: tokens.line, width: tokens.borderWidth),
          ),
          child: Text(text, style: AppTypography.section(tokens)),
        ),
      ),
    );
  }
}
