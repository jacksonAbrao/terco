import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/data/prayer_event_repository.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';

PrayerEvent ev(String id) => PrayerEvent(
      id: id,
      mysteryType: MysteryType.luminosos,
      decadeIndex: 3,
      completedAt: DateTime.utc(2026, 11, 28, 22, 30),
      localDate: '2026-11-28',
      tzOffsetMinutes: -180,
    );

void main() {
  late AppDatabase db;
  late PrayerEventRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = PrayerEventRepository(db);
  });
  tearDown(() => db.close());

  test('banco vazio devolve lista vazia', () async {
    expect(await repo.watchAll().first, isEmpty);
  });

  test('add + watchAll devolvem o evento com todos os campos', () async {
    await repo.add(ev('a'));
    final all = await repo.watchAll().first;
    expect(all, hasLength(1));
    final e = all.single;
    expect(e.id, 'a');
    expect(e.mysteryType, MysteryType.luminosos);
    expect(e.decadeIndex, 3);
    expect(e.completedAt, DateTime.utc(2026, 11, 28, 22, 30));
    expect(e.completedAt.isUtc, isTrue);
    expect(e.localDate, '2026-11-28');
    expect(e.tzOffsetMinutes, -180);
  });

  test('adicionar o mesmo id duas vezes não duplica', () async {
    await repo.add(ev('a'));
    await repo.add(ev('a'));
    expect(await repo.watchAll().first, hasLength(1));
  });
}
