import 'package:drift/drift.dart';

import '../domain/mystery.dart';
import 'db/app_database.dart';

class PrayerSession {
  const PrayerSession({
    required this.mystery,
    required this.stepIndex,
    required this.startedLocalDate,
  });

  final MysteryType mystery;
  final int stepIndex;
  final String startedLocalDate;
}

class SessionRepository {
  SessionRepository(this._db);

  final AppDatabase _db;
  static const _rowId = 1;

  Future<void> save(PrayerSession s) =>
      _db.into(_db.prayerSessions).insertOnConflictUpdate(PrayerSessionsCompanion.insert(
            id: const Value(_rowId),
            mystery: s.mystery.name,
            stepIndex: s.stepIndex,
            startedLocalDate: s.startedLocalDate,
          ));

  Future<PrayerSession?> load({required String today}) async {
    final row = await (_db.select(_db.prayerSessions)..where((t) => t.id.equals(_rowId))).getSingleOrNull();
    if (row == null) return null;
    if (row.startedLocalDate != today) {
      await clear();
      return null;
    }
    return PrayerSession(
      mystery: MysteryType.values.byName(row.mystery),
      stepIndex: row.stepIndex,
      startedLocalDate: row.startedLocalDate,
    );
  }

  Future<void> clear() => _db.delete(_db.prayerSessions).go();
}
