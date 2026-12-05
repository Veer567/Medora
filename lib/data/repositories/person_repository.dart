import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';

final personRepositoryProvider = Provider<PersonRepository>((Ref ref) {
  return PersonRepository(ref.watch(databaseProvider));
});

/// Profiles on this device (MEDIREM_SPEC.md §3.16).
class PersonRepository {
  PersonRepository(this._db);

  final AppDatabase _db;

  static const int maxPersons = 6;
  static const int maxNameLength = 24;

  /// Strips markup characters and limits length to 24 chars per Spec 3.16.
  static String sanitizeName(String raw) {
    final String stripped = raw.replaceAll(RegExp('[<>&"\'`]'), '').trim();
    if (stripped.length <= maxNameLength) {
      return stripped;
    }
    return stripped.substring(0, maxNameLength).trim();
  }

  Stream<List<Person>> watchPersons() {
    return (_db.select(_db.persons)
          ..orderBy(<OrderingTerm Function($PersonsTable)>[
            ($PersonsTable t) => OrderingTerm.desc(t.isOwner),
            ($PersonsTable t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  Future<List<Person>> getPersons() {
    return (_db.select(_db.persons)
          ..orderBy(<OrderingTerm Function($PersonsTable)>[
            ($PersonsTable t) => OrderingTerm.desc(t.isOwner),
            ($PersonsTable t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Future<Person?> getPerson(int id) {
    return (_db.select(
      _db.persons,
    )..where(($PersonsTable t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> addPerson(String rawName, {String? avatar}) async {
    final String name = sanitizeName(rawName);
    if (name.isEmpty) {
      throw ArgumentError('Person name cannot be empty.');
    }
    final List<Person> existing = await getPersons();
    if (existing.length >= maxPersons) {
      throw StateError('Maximum of $maxPersons people allowed on one device.');
    }
    return _db
        .into(_db.persons)
        .insert(
          PersonsCompanion.insert(
            name: name,
            avatar: Value<String?>(avatar),
            isOwner: const Value<bool>(false),
          ),
        );
  }

  Future<void> renamePerson(int id, String rawName) async {
    final String name = sanitizeName(rawName);
    if (name.isEmpty) {
      throw ArgumentError('Person name cannot be empty.');
    }
    await _db.transaction(() async {
      final Person? target = await getPerson(id);
      if (target == null) {
        return;
      }
      await (_db.update(_db.persons)
            ..where(($PersonsTable t) => t.id.equals(id)))
          .write(PersonsCompanion(name: Value<String>(name)));
      if (target.isOwner) {
        final UserSetting? settings = await (_db.select(
          _db.userSettings,
        )..limit(1)).getSingleOrNull();
        if (settings != null) {
          await (_db.update(_db.userSettings)
                ..where(($UserSettingsTable t) => t.id.equals(settings.id)))
              .write(UserSettingsCompanion(ownerName: Value<String>(name)));
        }
      }
    });
  }

  /// Deletes a non-owner profile and all of their medicines, schedules, doses,
  /// and as-needed logs inside a transaction (Spec 3.16).
  Future<void> removePerson(int id) async {
    await _db.transaction(() async {
      final Person? target = await getPerson(id);
      if (target == null) {
        return;
      }
      if (target.isOwner) {
        throw StateError('The owner profile cannot be removed.');
      }
      await (_db.delete(
        _db.asNeededLogs,
      )..where(($AsNeededLogsTable t) => t.personId.equals(id))).go();
      await (_db.delete(
        _db.doseEvents,
      )..where(($DoseEventsTable t) => t.personId.equals(id))).go();
      await (_db.delete(
        _db.schedules,
      )..where(($SchedulesTable t) => t.personId.equals(id))).go();
      await (_db.delete(
        _db.medicines,
      )..where(($MedicinesTable t) => t.personId.equals(id))).go();
      await (_db.delete(
        _db.persons,
      )..where(($PersonsTable t) => t.id.equals(id))).go();
    });
  }

  /// Marks [personId]'s weekly tray as filled through [filledUntilDate]
  /// (`'YYYY-MM-DD'`) and records [weekRefillReminderAt] (Spec §3.2).
  Future<void> setWeekTrayFilled({
    required int personId,
    required String filledUntilDate,
    required DateTime weekRefillReminderAt,
  }) async {
    await (_db.update(
      _db.persons,
    )..where(($PersonsTable t) => t.id.equals(personId))).write(
      PersonsCompanion(
        filledUntilDate: Value<String?>(filledUntilDate),
        weekRefillReminderAt: Value<DateTime?>(weekRefillReminderAt),
      ),
    );
  }

  /// Clears [personId]'s weekly tray fill state and Saturday refill reminder.
  Future<void> clearWeekTrayFill(int personId) async {
    await (_db.update(
      _db.persons,
    )..where(($PersonsTable t) => t.id.equals(personId))).write(
      const PersonsCompanion(
        filledUntilDate: Value<String?>(null),
        weekRefillReminderAt: Value<DateTime?>(null),
      ),
    );
  }

  /// Sets a bit in [personId]'s 15-min follow-up reminder bitmask (Spec §3.4:
  /// `1` = Morning, `2` = Afternoon, `4` = Evening/Night).
  Future<void> enableFollowUpSlotMask(int personId, int maskBit) async {
    final Person? existing = await getPerson(personId);
    if (existing == null) {
      return;
    }
    final int nextMask = (existing.followUpSlotMask | maskBit) & 0x7;
    await (_db.update(_db.persons)
          ..where(($PersonsTable t) => t.id.equals(personId)))
        .write(PersonsCompanion(followUpSlotMask: Value<int>(nextMask)));
  }

  /// Clears a bit (or all bits if `null`) in [personId]'s follow-up bitmask.
  Future<void> clearFollowUpSlotMask(int personId, {int? maskBit}) async {
    final Person? existing = await getPerson(personId);
    if (existing == null) {
      return;
    }
    final int nextMask = maskBit == null
        ? 0
        : (existing.followUpSlotMask & ~maskBit) & 0x7;
    await (_db.update(_db.persons)
          ..where(($PersonsTable t) => t.id.equals(personId)))
        .write(PersonsCompanion(followUpSlotMask: Value<int>(nextMask)));
  }
}
