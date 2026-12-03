import 'dart:convert';
import 'dart:typed_data';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/color_hex.dart';
import '../../../../core/theme/medirem_theme_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/pill_view.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/notifications/notification_service.dart';
import '../../../../data/repositories/data_management_repository.dart';
import '../../../../data/repositories/medicine_lifecycle_service.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../data/repositories/slot_calculator.dart';
import '../../../today/application/today_providers.dart';
import 'backup_restore_sheets.dart';

const String kMedicalDisclaimerText =
    'MediRem is a reminder tool. It doesn\'t give medical advice, doesn\'t diagnose anything and never tells you what dose to take. Always follow your doctor\'s or pharmacist\'s instructions.';

Future<void> showSettingsInfoSheet(
  BuildContext context, {
  required String title,
  required String body,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final tokens = context.tokens;
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (BuildContext ctx) => SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(title, style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 10),
          Text(body, style: AppTypography.body(tokens)),
          const SizedBox(height: 18),
          if (actionLabel != null && onAction != null) ...<Widget>[
            AppButton(
              text: actionLabel,
              isFullWidth: true,
              onPressed: () {
                Navigator.of(ctx).pop();
                onAction();
              },
            ),
            const SizedBox(height: 8),
          ],
          AppButton(
            text: 'Done',
            variant: AppButtonVariant.soft,
            isFullWidth: true,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    ),
  );
}

Future<void> showBatteryReliabilitySheet(BuildContext context) {
  return showSettingsInfoSheet(
    context,
    title: 'Keep reminders reliable',
    body:
        'On some phones (Xiaomi, Oppo, Samsung and others), battery saving can stop reminders.\n\n'
        '1. Open your phone\'s battery settings for MediRem.\n'
        '2. Choose "No restrictions" or "Unrestricted".\n'
        '3. If your phone has an "Autostart" switch, turn it on for MediRem.',
    actionLabel: 'Open battery settings',
    onAction: () =>
        AppSettings.openAppSettings(type: AppSettingsType.batteryOptimization),
  );
}

Future<void> showDndGuideSheet(BuildContext context) {
  return showSettingsInfoSheet(
    context,
    title: 'Do Not Disturb',
    body:
        'MediRem reminders follow your phone\'s Do Not Disturb rules. To hear them while it is on, allow MediRem in your Do Not Disturb exceptions, or choose a mode that allows alarms and notifications from the apps you pick. MediRem does not ask for special system access in v1.',
    actionLabel: 'Open notification settings',
    onAction: () =>
        AppSettings.openAppSettings(type: AppSettingsType.notification),
  );
}

Future<void> showMyPharmacySheet(
  BuildContext context,
  WidgetRef ref,
  UserSetting? settings,
) async {
  final TextEditingController nameCtrl = TextEditingController(
    text: settings?.myPharmacyName ?? '',
  );
  final TextEditingController phoneCtrl = TextEditingController(
    text: settings?.myPharmacyPhone ?? '',
  );

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (BuildContext ctx) {
      final tokens = context.tokens;
      String? error;
      return StatefulBuilder(
        builder: (BuildContext ctx, StateSetter setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.viewInsetsOf(ctx).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('My pharmacy', style: AppTypography.serifHeader(tokens)),
              const SizedBox(height: 6),
              Text(
                'Your usual chemist. Saved encrypted on this phone, shown first when you refill, and works offline.',
                style: AppTypography.small(tokens),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                maxLength: 40,
                style: AppTypography.body(tokens),
                decoration: InputDecoration(
                  labelText: 'Pharmacy name',
                  hintText: 'Name, for example Shree Medical',
                  errorText: error,
                  counterText: '',
                  filled: true,
                  fillColor: tokens.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      tokens.radiusCompartment,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneCtrl,
                maxLength: 20,
                keyboardType: TextInputType.phone,
                style: AppTypography.body(tokens),
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  counterText: '',
                  filled: true,
                  fillColor: tokens.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      tokens.radiusCompartment,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: AppButton(
                      text: 'Save',
                      onPressed: () async {
                        final String cleanName = nameCtrl.text
                            .replaceAll(RegExp('[<>&"\'`]'), '')
                            .trim();
                        final String cleanPhone = phoneCtrl.text
                            .replaceAll(RegExp(r'[^0-9+ ]'), '')
                            .trim();
                        if (cleanName.isEmpty) {
                          setSheetState(
                            () => error = 'Type the pharmacy name.',
                          );
                          return;
                        }
                        await ref
                            .read(settingsRepositoryProvider)
                            .setMyPharmacy(
                              name: cleanName,
                              phone: cleanPhone.isEmpty ? null : cleanPhone,
                            );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            const SnackBar(
                              content: Text('Saved as your pharmacy'),
                            ),
                          );
                      },
                    ),
                  ),
                  if ((settings?.myPharmacyName ?? '').isNotEmpty) ...<Widget>[
                    const SizedBox(width: 8),
                    AppButton(
                      text: 'Remove',
                      variant: AppButtonVariant.danger,
                      onPressed: () async {
                        await ref
                            .read(settingsRepositoryProvider)
                            .setMyPharmacy(name: null, phone: null);
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop();
                        }
                      },
                    ),
                  ],
                  const SizedBox(width: 8),
                  AppButton(
                    text: 'Cancel',
                    variant: AppButtonVariant.soft,
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  nameCtrl.dispose();
  phoneCtrl.dispose();
}

/// Lists archived medicines with Restore (to previousStatus) and Delete forever
/// (second confirmation) per Spec §3.14.
Future<void> showDeletedMedicinesSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (BuildContext ctx) => _DeletedMedicinesSheet(ref: ref),
  );
}

class _DeletedMedicinesSheet extends StatelessWidget {
  const _DeletedMedicinesSheet({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final AppDatabase db = ref.watch(databaseProvider);

    return StreamBuilder<List<Medicine>>(
      stream: (db.select(
        db.medicines,
      )..where(($MedicinesTable t) => t.status.equals('archived'))).watch(),
      builder: (BuildContext ctx, AsyncSnapshot<List<Medicine>> snap) {
        final List<Medicine> archived = snap.data ?? const <Medicine>[];
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Deleted medicines',
                style: AppTypography.serifHeader(tokens),
              ),
              const SizedBox(height: 6),
              if (archived.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No deleted medicines right now.',
                    style: AppTypography.small(tokens),
                  ),
                )
              else
                for (final Medicine m in archived)
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(12),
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
                            PillView(
                              color: colorFromHex(m.colorHex),
                              shape: PillShape.fromString(m.shape),
                              scale: 0.85,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${m.name} ${m.strength}'.trim(),
                                style: AppTypography.bodyBold(tokens),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            AppButton(
                              text: 'Restore',
                              variant: AppButtonVariant.soft,
                              onPressed: () async {
                                await ref
                                    .read(medicineLifecycleServiceProvider)
                                    .restoreArchivedMedicine(
                                      m.id,
                                      now: ref.read(clockProvider)(),
                                    );
                              },
                            ),
                            AppButton(
                              text: 'Delete forever',
                              variant: AppButtonVariant.danger,
                              onPressed: () async {
                                final bool?
                                confirm = await showModalBottomSheet<bool>(
                                  context: ctx,
                                  useSafeArea: true,
                                  builder: (BuildContext confirmCtx) => Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        Text(
                                          'Delete ${m.name} forever?',
                                          style: AppTypography.serifHeader(
                                            tokens,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'This permanently deletes ${m.name} and all of its dose history. It cannot be undone.',
                                          style: AppTypography.body(tokens),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: AppButton(
                                                text: 'Delete forever',
                                                variant:
                                                    AppButtonVariant.danger,
                                                onPressed: () => Navigator.of(
                                                  confirmCtx,
                                                ).pop(true),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            AppButton(
                                              text: 'Cancel',
                                              variant: AppButtonVariant.soft,
                                              onPressed: () => Navigator.of(
                                                confirmCtx,
                                              ).pop(false),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                if (confirm == true) {
                                  await ref
                                      .read(medicineLifecycleServiceProvider)
                                      .deleteForever(
                                        m.id,
                                        now: ref.read(clockProvider)(),
                                      );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Done',
                variant: AppButtonVariant.soft,
                isFullWidth: true,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Readable JSON export confirmation + share sheet (Master Rule 9, Spec §3.11).
Future<void> confirmAndExportPlainData(
  BuildContext context,
  WidgetRef ref, {
  required DateTime now,
}) async {
  final tokens = context.tokens;
  final bool? ok = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (BuildContext ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Export my data', style: AppTypography.serifHeader(tokens)),
          const SizedBox(height: 8),
          Text(
            'This exports a readable JSON copy of your medicines and history to save wherever you choose. It is not encrypted — use "Back up now" for a locked backup.',
            style: AppTypography.body(tokens),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Export JSON',
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  if (ok != true) return;

  final String jsonText = await ref
      .read(dataManagementRepositoryProvider)
      .exportAllDataAsJson();
  final String fileName =
      'medirem-export-${SlotCalculator.formatDateKey(now)}.json';
  await ref
      .read(backupTransferGatewayProvider)
      .shareBytes(
        bytes: Uint8List.fromList(utf8.encode(jsonText)),
        fileName: fileName,
        mimeType: 'application/json',
      );
}

/// Delete-all confirmation wiping every table, key, scheduled reminder, and
/// resetting the owner & settings row cleanly (Spec §3.11 & Master Rule 9).
Future<void> showDeleteAllDataConfirmSheet(
  BuildContext context,
  WidgetRef ref,
) async {
  final tokens = context.tokens;
  final bool? ok = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    builder: (BuildContext ctx) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Delete all data on this phone?',
            style: AppTypography.serifHeader(tokens),
          ),
          const SizedBox(height: 8),
          Text(
            'This removes every person, medicine, dose, and your settings from this phone, and stops all reminders. Any backup file you saved earlier is not affected. It cannot be undone.',
            style: AppTypography.body(tokens),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Delete everything',
                  variant: AppButtonVariant.danger,
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ),
              const SizedBox(width: 10),
              AppButton(
                text: 'Cancel',
                variant: AppButtonVariant.soft,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        ],
      ),
    ),
  );
  if (ok != true) return;

  try {
    await ref.read(notificationServiceProvider).cancelAll();
  } catch (_) {}
  await ref.read(dataManagementRepositoryProvider).deleteAllData();
  ref.read(selectedPersonProvider.notifier).select(1);

  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('All data deleted')));
  }
}
