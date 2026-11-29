import 'package:drift/drift.dart';

import '../domain/mystery.dart';
import '../domain/prayer_event.dart';
import 'db/app_database.dart';

extension PrayerEventRow on PrayerEvent {
  PrayerEventsCompanion toRow() => PrayerEventsCompanion.insert(
        id: id,
        mysteryType: mysteryType.name,
        decadeIndex: decadeIndex,
        completedAtMs: completedAt.toUtc().millisecondsSinceEpoch,
        localDate: localDate,
        tzOffsetMinutes: tzOffsetMinutes,
      );

  static PrayerEvent fromRow(PrayerEventRecord r) => PrayerEvent(
        id: r.id,
        mysteryType: MysteryType.values.byName(r.mysteryType),
        decadeIndex: r.decadeIndex,
        completedAt: DateTime.fromMillisecondsSinceEpoch(r.completedAtMs, isUtc: true),
        localDate: r.localDate,
        tzOffsetMinutes: r.tzOffsetMinutes,
      );
}

class PrayerEventRepository {
  PrayerEventRepository(this._db);

  final AppDatabase _db;

  Future<void> add(PrayerEvent e) =>
      _db.into(_db.prayerEvents).insert(e.toRow(), mode: InsertMode.insertOrIgnore);

  Stream<List<PrayerEvent>> watchAll() => _db
      .select(_db.prayerEvents)
      .watch()
      .map((rows) => rows.map(PrayerEventRow.fromRow).toList());
}
