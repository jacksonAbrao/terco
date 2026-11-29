import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/data/session_repository.dart';
import 'package:terco/domain/mystery.dart';

void main() {
  late AppDatabase db;
  late SessionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = SessionRepository(db);
  });
  tearDown(() => db.close());

  const today = '2026-11-28';
  final s = PrayerSession(
      mystery: MysteryType.dolorosos, stepIndex: 17, startedLocalDate: today);

  test('load sem sessão devolve null', () async {
    expect(await repo.load(today: today), isNull);
  });

  test('load devolve a sessão salva se for de hoje', () async {
    await repo.save(s);
    final r = await repo.load(today: today);
    expect(r?.mystery, MysteryType.dolorosos);
    expect(r?.stepIndex, 17);
    expect(r?.startedLocalDate, today);
  });

  test('save sobrescreve a sessão anterior', () async {
    await repo.save(s);
    await repo.save(PrayerSession(
        mystery: MysteryType.dolorosos, stepIndex: 20, startedLocalDate: today));
    expect((await repo.load(today: today))?.stepIndex, 20);
  });

  test('sessão de outro dia devolve null e é apagada', () async {
    await repo.save(s);
    expect(await repo.load(today: '2026-11-29'), isNull);
    expect(await repo.load(today: today), isNull, reason: 'foi limpa');
  });

  test('clear apaga', () async {
    await repo.save(s);
    await repo.clear();
    expect(await repo.load(today: today), isNull);
  });
}
