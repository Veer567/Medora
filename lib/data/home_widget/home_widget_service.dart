import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../../core/formatting/time_formatter.dart';
import '../../core/logging/app_logger.dart';
import '../database/app_database.dart';
import '../notifications/notification_service.dart';
import '../repositories/dose_repository.dart';
import '../repositories/medicine_repository.dart';
import '../repositories/person_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/slot_calculator.dart';

/// Top-level background entry point invoked when tapping **Taken** or switching
/// person directly on the home-screen widget while the app is closed.
@pragma('vm:entry-point')
Future<void> mediremHomeWidgetCallback(Uri? uri) async {
  if (uri == null) return;
  WidgetsFlutterBinding.ensureInitialized();
  await ensureTimezoneConfigured();

  final AppDatabase db = AppDatabase();
  try {
    if (uri.host == 'widget' && uri.path == '/take') {
      final String rawIds = uri.queryParameters['ids'] ?? '';
      final List<int> doseIds = rawIds
          .split(',')
          .map((String s) => int.tryParse(s.trim()))
          .whereType<int>()
          .toList(growable: false);
      if (doseIds.isNotEmpty) {
        final DoseRepository doseRepo = DoseRepository(db);
        await doseRepo.markManyTaken(doseIds);
        try {
          await NotificationService(
            db: db,
            doseRepo: doseRepo,
            medRepo: MedicineRepository(db),
            settingsRepo: SettingsRepository(db),
          ).reconcileAll();
        } catch (e) {
          AppLogger.info('Widget reconcile skipped: ${e.runtimeType}');
        }
      }
    } else if (uri.host == 'widget' && uri.path == '/cycle_person') {
      final List<Person> persons = await db.select(db.persons).get();
      if (persons.length > 1) {
        final int currentId =
            await HomeWidget.getWidgetData<int>(
              HomeWidgetService.keyPersonId,
              defaultValue: persons.first.id,
            ) ??
            persons.first.id;
        final int idx = persons.indexWhere((Person p) => p.id == currentId);
        final Person next = persons[(idx + 1) % persons.length];
        await HomeWidget.saveWidgetData<int>(
          HomeWidgetService.keyPersonId,
          next.id,
        );
      }
    }

    await HomeWidgetService.syncFromDatabase(db);
  } catch (e) {
    AppLogger.warning('HomeWidget callback failed', e);
  } finally {
    await db.close();
  }
}

/// Pure, testable snapshot pushed to Android HomeWidget / iOS WidgetKit
/// (MEDIREM_SPEC.md §3.12, §3.16).
class HomeWidgetSnapshot {
  const HomeWidgetSnapshot({
    required this.nextLabel,
    required this.titleLabel,
    required this.pillColorHex,
    required this.doseIdsCsv,
    required this.hasPendingDose,
    required this.personId,
    required this.personLabel,
  });

  final String nextLabel;
  final String titleLabel;
  final String pillColorHex;
  final String doseIdsCsv;
  final bool hasPendingDose;
  final int personId;
  final String personLabel;

  /// Computes the widget state strictly honoring [settings.lockScreenPrivacy].
  /// When privacy is enabled (default ON), medicine and person names are omitted.
  static HomeWidgetSnapshot compute({
    required List<DoseEvent> doses,
    required List<Medicine> medicines,
    required Person person,
    required bool multiPerson,
    required UserSetting settings,
    required DateTime now,
    bool systemUses24Hour = false,
  }) {
    final bool hideNames = settings.lockScreenPrivacy;
    final String personLabel = (!hideNames && multiPerson) ? person.name : '';

    final Map<int, Medicine> medsById = <int, Medicine>{
      for (final Medicine m in medicines) m.id: m,
    };

    final String todayKey = SlotCalculator.formatDateKey(
      SlotCalculator.logicalDateOf(
        now,
        dayStartMinutes: settings.dayStartMinutes,
      ),
    );

    final List<DoseEvent> pending =
        doses
            .where(
              (DoseEvent d) =>
                  d.personId == person.id &&
                  d.logicalDate == todayKey &&
                  d.status == 'pending',
            )
            .toList()
          ..sort(
            (DoseEvent a, DoseEvent b) => a.plannedAt.compareTo(b.plannedAt),
          );

    if (pending.isEmpty) {
      final bool anyToday = doses.any(
        (DoseEvent d) => d.personId == person.id && d.logicalDate == todayKey,
      );
      return HomeWidgetSnapshot(
        nextLabel: anyToday ? 'All caught up today' : 'No doses scheduled',
        titleLabel: hideNames
            ? 'MediRem'
            : (anyToday ? 'Today\'s tray is done' : 'Tap to add medicines'),
        pillColorHex: '#2F7D4F',
        doseIdsCsv: '',
        hasPendingDose: false,
        personId: person.id,
        personLabel: personLabel,
      );
    }

    final DateTime nextAt = pending.first.plannedAt;
    final List<DoseEvent> group = pending
        .where(
          (DoseEvent d) => d.plannedAt.difference(nextAt).inMinutes.abs() <= 1,
        )
        .toList(growable: false);
    final Medicine? firstMed = medsById[group.first.medicineId];
    final TimeFormatPreference pref = TimeFormatPreference.fromStorage(
      settings.timeFormat,
    );
    final String timeStr = TimeFormatter.formatTime(
      nextAt,
      preference: pref,
      systemUses24Hour: systemUses24Hour,
    );

    final String titleLabel;
    if (hideNames) {
      titleLabel = 'Your next pill';
    } else if (group.length > 1) {
      titleLabel = '${group.length} medicines';
    } else if (firstMed != null) {
      final String s = firstMed.strength.trim();
      titleLabel = s.isEmpty ? firstMed.name : '${firstMed.name} $s';
    } else {
      titleLabel = 'Your next pill';
    }

    return HomeWidgetSnapshot(
      nextLabel: 'Next · $timeStr',
      titleLabel: titleLabel,
      pillColorHex: firstMed?.colorHex ?? '#E6A23C',
      doseIdsCsv: group.map((DoseEvent d) => d.id.toString()).join(','),
      hasPendingDose: true,
      personId: person.id,
      personLabel: personLabel,
    );
  }
}

class HomeWidgetService {
  HomeWidgetService._();

  static const String androidProviderName = 'MediRemWidgetProvider';
  static const String iosWidgetName = 'MediRemWidget';

  static const String keyNextLabel = 'medirem_widget_next_label';
  static const String keyTitle = 'medirem_widget_title';
  static const String keyColorHex = 'medirem_widget_color_hex';
  static const String keyDoseIds = 'medirem_widget_dose_ids';
  static const String keyHasDose = 'medirem_widget_has_dose';
  static const String keyPersonId = 'medirem_widget_person_id';
  static const String keyPersonLabel = 'medirem_widget_person_label';

  static bool _isFlutterTest() {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }

  static Future<void> syncFromDatabase(
    AppDatabase db, {
    DateTime? now,
    bool updateNative = true,
  }) async {
    if (updateNative && _isFlutterTest()) return;
    try {
      final DateTime current = now ?? DateTime.now();
      final UserSetting settings = await SettingsRepository(db).getSettings();
      final List<Person> persons = await PersonRepository(db).getPersons();
      if (persons.isEmpty) return;

      int? configuredId;
      if (updateNative) {
        try {
          configuredId = await HomeWidget.getWidgetData<int>(keyPersonId);
        } catch (_) {}
      }

      final Person targetPerson = persons.firstWhere(
        (Person p) => p.id == configuredId,
        orElse: () => persons.firstWhere(
          (Person p) => p.isOwner,
          orElse: () => persons.first,
        ),
      );

      final DateTime from = current.subtract(const Duration(days: 1));
      final DateTime to = current.add(const Duration(days: 1));
      final List<DoseEvent> doses = await DoseRepository(
        db,
      ).getDosesForRange(personId: targetPerson.id, from: from, to: to);
      final List<Medicine> meds = await db.select(db.medicines).get();
      final bool system24 = await querySystemUses24Hour();

      final HomeWidgetSnapshot snap = HomeWidgetSnapshot.compute(
        doses: doses,
        medicines: meds,
        person: targetPerson,
        multiPerson: persons.length > 1,
        settings: settings,
        now: current,
        systemUses24Hour: system24,
      );

      if (!updateNative) return;
      await Future.wait<void>(<Future<void>>[
        HomeWidget.saveWidgetData<String>(keyNextLabel, snap.nextLabel),
        HomeWidget.saveWidgetData<String>(keyTitle, snap.titleLabel),
        HomeWidget.saveWidgetData<String>(keyColorHex, snap.pillColorHex),
        HomeWidget.saveWidgetData<String>(keyDoseIds, snap.doseIdsCsv),
        HomeWidget.saveWidgetData<bool>(keyHasDose, snap.hasPendingDose),
        HomeWidget.saveWidgetData<int>(keyPersonId, snap.personId),
        HomeWidget.saveWidgetData<String>(keyPersonLabel, snap.personLabel),
      ]);
      await HomeWidget.updateWidget(
        androidName: androidProviderName,
        iOSName: iosWidgetName,
      );
    } catch (_) {
      // Best-effort; never block UI or fail headless widget tests.
    }
  }
}
