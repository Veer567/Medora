import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/time_formatter.dart';
import '../../../../core/platform/external_links.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/status_tag.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../../data/repositories/medicine_repository.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../today/application/today_providers.dart';
import '../../../today/application/today_view_model.dart';

class SamplePharmacy {
  const SamplePharmacy({
    required this.name,
    required this.distanceLabel,
    required this.hoursLabel,
    required this.isOpen,
    this.phone = '+911800102000',
  });

  final String name;
  final String distanceLabel;
  final String hoursLabel;
  final bool isOpen;
  final String phone;
}

const List<SamplePharmacy> kSampleNearbyPharmacies = <SamplePharmacy>[
  SamplePharmacy(
    name: 'Apollo Pharmacy',
    distanceLabel: '0.4 km',
    hoursLabel: 'Open · closes 11 PM',
    isOpen: true,
    phone: '+9118605001066',
  ),
  SamplePharmacy(
    name: 'Sanjivani Medical',
    distanceLabel: '0.9 km',
    hoursLabel: 'Open 24 hours',
    isOpen: true,
    phone: '+911122334455',
  ),
  SamplePharmacy(
    name: 'Shree Chemist',
    distanceLabel: '1.6 km',
    hoursLabel: 'Closed · opens 8 AM',
    isOpen: false,
    phone: '+919988776655',
  ),
];

/// Refill sheet per Spec §3.7 & §3.23.
Future<void> showRefillSheet(
  BuildContext context,
  WidgetRef ref, {
  required Medicine medicine,
  required List<Schedule> schedules,
  UserSetting? settings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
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

  Future<void> _call(String name, String phone) async {
    final bool ok = await callPhoneNumber(
      widget.ref.read(externalLinksGatewayProvider),
      phone,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('Call $name: $phone')));
    }
  }

  Future<void> _directions(String query) async {
    final bool ok = await openPharmacyDirections(
      widget.ref.read(externalLinksGatewayProvider),
      query,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text('Directions to $query')));
    }
  }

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

    final String? savedName = widget.settings?.myPharmacyName;
    final String? savedPhone = widget.settings?.myPharmacyPhone;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Refill ${med.name}', style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 4),
          Text(stockLine, style: AppTypography.body(tokens)),
          if (savedName != null && savedName.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Text('MY PHARMACY', style: AppTypography.micro(tokens)),
            const SizedBox(height: 6),
            _pharmacyCard(
              context,
              name: savedName,
              subtitle: (savedPhone != null && savedPhone.isNotEmpty)
                  ? savedPhone
                  : 'Saved on this phone',
              tag: const StatusTag('Saved'),
              onCall: (savedPhone != null && savedPhone.isNotEmpty)
                  ? () => _call(savedName, savedPhone)
                  : null,
              onDirections: () => _directions(savedName),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'NEARBY · SAMPLE RESULTS (LIVE IN PHASE 8)',
            style: AppTypography.micro(tokens),
          ),
          const SizedBox(height: 6),
          for (final SamplePharmacy ph in kSampleNearbyPharmacies) ...<Widget>[
            _pharmacyCard(
              context,
              name: ph.name,
              subtitle: '${ph.distanceLabel} · ${ph.hoursLabel}',
              tag: ph.isOpen
                  ? const StatusTag.ok('Open')
                  : const StatusTag.warn('Closed'),
              onCall: () => _call(ph.name, ph.phone),
              onDirections: () => _directions(ph.name),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          Text('ALREADY GOT MORE?', style: AppTypography.micro(tokens)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.card,
              borderRadius: BorderRadius.circular(tokens.radiusCard),
              border: Border.all(color: tokens.line, width: tokens.borderWidth),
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
    );
  }

  Widget _pharmacyCard(
    BuildContext context, {
    required String name,
    required String subtitle,
    required Widget tag,
    VoidCallback? onCall,
    required VoidCallback onDirections,
  }) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        border: Border.all(color: tokens.line, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(name, style: AppTypography.bodyBold(tokens)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppTypography.small(tokens)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              tag,
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (onCall != null)
                AppButton(
                  text: 'Call',
                  variant: AppButtonVariant.soft,
                  icon: AppIcon(AppIconType.phone, size: 16, color: tokens.ink),
                  onPressed: onCall,
                ),
              AppButton(
                text: 'Directions',
                icon: AppIcon(AppIconType.nav, size: 16, color: tokens.on),
                onPressed: onDirections,
              ),
            ],
          ),
        ],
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
