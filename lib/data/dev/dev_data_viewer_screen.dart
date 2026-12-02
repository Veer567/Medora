import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/formatting/time_formatter.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/medirem_theme_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/status_tag.dart';
import '../database/app_database.dart';
import '../repositories/data_management_repository.dart';
import '../repositories/dose_repository.dart';
import '../repositories/medicine_repository.dart';
import 'demo_seed.dart';

class DevDataViewerScreen extends ConsumerStatefulWidget {
  const DevDataViewerScreen({super.key});

  @override
  ConsumerState<DevDataViewerScreen> createState() =>
      _DevDataViewerScreenState();
}

class _DevDataViewerScreenState extends ConsumerState<DevDataViewerScreen> {
  String? _jsonExport;
  String? _statusMessage;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const Scaffold(
        body: Center(child: Text('Dev viewer available in debug mode only.')),
      );
    }

    final tokens = context.tokens;
    final db = ref.watch(databaseProvider);
    final medRepo = ref.watch(medicineRepositoryProvider);
    final doseRepo = ref.watch(doseRepositoryProvider);
    final dataRepo = ref.watch(dataManagementRepositoryProvider);

    return Scaffold(
      backgroundColor: tokens.bg,
      appBar: AppBar(
        title: Text(
          'Dev Data Viewer',
          style: AppTypography.serifHeader(tokens),
        ),
        backgroundColor: tokens.card,
        elevation: 0,
        iconTheme: IconThemeData(color: tokens.ink),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          // Status Card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const StatusTag.ok('ACTIVE'),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Encrypted Local Database',
                        style: AppTypography.bodyBold(tokens),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Engine: SQLite3MultipleCiphers (256-bit AES). Data at rest is encrypted on disk.',
                  style: AppTypography.small(tokens),
                ),
                if (_statusMessage != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    _statusMessage!,
                    style: AppTypography.small(
                      tokens,
                    ).copyWith(color: tokens.ok),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Actions
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  text: 'Seed Demo Data',
                  variant: AppButtonVariant.primary,
                  onPressed: () async {
                    await DemoSeed.seedDemoData(db);
                    setState(() {
                      _statusMessage = 'Demo data successfully seeded!';
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Export JSON',
                  variant: AppButtonVariant.soft,
                  onPressed: () async {
                    final json = await dataRepo.exportAllDataAsJson();
                    setState(() {
                      _jsonExport = json;
                      _statusMessage = 'Exported MRBK1 JSON below.';
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppButton(
            text: 'Delete All Data (Wipe & Re-init)',
            variant: AppButtonVariant.danger,
            onPressed: () async {
              await dataRepo.deleteAllData();
              setState(() {
                _jsonExport = null;
                _statusMessage = 'All database records wiped.';
              });
            },
          ),
          const SizedBox(height: 24),

          // Medicines Section
          Text('Medicines & Stock', style: AppTypography.section(tokens)),
          const SizedBox(height: 8),
          StreamBuilder<List<Medicine>>(
            stream: medRepo.watchMedicines(personId: 1),
            builder: (BuildContext context, AsyncSnapshot<List<Medicine>> snapshot) {
              final meds = snapshot.data ?? <Medicine>[];
              if (meds.isEmpty) {
                return AppCard(
                  child: Text(
                    'No active medicines found. Tap "Seed Demo Data" above.',
                    style: AppTypography.body(
                      tokens,
                    ).copyWith(color: tokens.mute),
                  ),
                );
              }
              return Column(
                children: meds.map((Medicine m) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  m.name,
                                  style: AppTypography.bodyBold(tokens),
                                ),
                                Text(
                                  '${m.strength} • ${m.shape} • ${m.genericName}',
                                  style: AppTypography.small(tokens),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'Stock: ${m.stockCount.toInt()}',
                            style: AppTypography.bodyBold(tokens),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),

          // Today's Doses Section
          Text('Dose Events (Today)', style: AppTypography.section(tokens)),
          const SizedBox(height: 8),
          StreamBuilder<List<DoseEvent>>(
            stream: doseRepo.watchTodayDoses(personId: 1),
            builder:
                (
                  BuildContext context,
                  AsyncSnapshot<List<DoseEvent>> snapshot,
                ) {
                  final doses = snapshot.data ?? <DoseEvent>[];
                  if (doses.isEmpty) {
                    return AppCard(
                      child: Text(
                        'No dose events generated for today.',
                        style: AppTypography.body(
                          tokens,
                        ).copyWith(color: tokens.mute),
                      ),
                    );
                  }
                  return Column(
                    children: doses.map((DoseEvent d) {
                      final timeStr = TimeFormatter.formatTime(
                        d.plannedAt,
                        systemUses24Hour: MediaQuery.alwaysUse24HourFormatOf(
                          context,
                        ),
                      );
                      final isTaken = d.status == 'taken';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          child: Row(
                            children: <Widget>[
                              Text(
                                timeStr,
                                style: AppTypography.bodyBold(tokens),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Med #${d.medicineId} • ${d.amount} dose',
                                  style: AppTypography.body(tokens),
                                ),
                              ),
                              StatusTag(
                                d.status.toUpperCase(),
                                variant: isTaken
                                    ? StatusTagVariant.ok
                                    : StatusTagVariant.standard,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
          ),

          // JSON Export Output
          if (_jsonExport != null) ...<Widget>[
            const SizedBox(height: 24),
            Text('MRBK1 JSON Export', style: AppTypography.section(tokens)),
            const SizedBox(height: 8),
            AppCard(
              child: SelectableText(
                _jsonExport!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
