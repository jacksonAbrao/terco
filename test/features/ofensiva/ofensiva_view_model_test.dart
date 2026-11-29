import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/domain/streak_calculator.dart';
import 'package:terco/features/ofensiva/ofensiva_view_model.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime(2026, 11, 28, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => now),
    ]);
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  PrayerEvent ev(String date, [int n = 1]) => PrayerEvent(
        id: '$date-$n', mysteryType: MysteryType.gozosos, decadeIndex: n,
        completedAt: DateTime.utc(2026, 11, 28), localDate: date, tzOffsetMinutes: 0,
      );

  Future<OfensivaState> load(List<PrayerEvent> events) async {
    for (final e in events) {
      await container.read(prayerEventRepositoryProvider).add(e);
    }
    container.listen(ofensivaViewModelProvider, (_, _) {});
    return container.read(ofensivaViewModelProvider.future);
  }

  test('o estado reflete calculateStreak', () async {
    final events = [ev('2026-11-25'), ev('2026-11-26'), ev('2026-11-27', 1), ev('2026-11-27', 2), ev('2026-11-10')];
    final s = await load(events);
    final expected = calculateStreak(events, today: '2026-11-28');
    expect(s.current, expected.current);
    expect(s.longest, expected.longest);
    expect(s.current, 3);
    expect(s.longest, 3);
  });

  test('hoje sem oração é pendente e não zera a sequência', () async {
    final s = await load([ev('2026-11-26'), ev('2026-11-27')]);
    expect(s.todayPending, isTrue);
    expect(s.current, 2);
  });

  test('hoje rezado não é pendente', () async {
    final s = await load([ev('2026-11-27'), ev('2026-11-28')]);
    expect(s.todayPending, isFalse);
  });

  test('mostra o mês atual com os dias rezados dele', () async {
    final s = await load([ev('2026-11-27'), ev('2026-10-30'), ev('2026-11-02')]);
    expect(s.year, 2026);
    expect(s.month, 11);
    expect(s.prayedInMonth, {2, 27});
  });

  test('navegar de mês preserva os dias rezados', () async {
    await load([ev('2026-11-27'), ev('2026-10-30'), ev('2026-10-05')]);
    final vm = container.read(ofensivaViewModelProvider.notifier);
    await vm.mesAnterior();
    var s = container.read(ofensivaViewModelProvider).value!;
    expect((s.year, s.month), (2026, 10));
    expect(s.prayedInMonth, {5, 30});
    await vm.proximoMes();
    s = container.read(ofensivaViewModelProvider).value!;
    expect((s.year, s.month), (2026, 11));
    expect(s.prayedInMonth, {27});
  });

  test('mês anterior atravessa o ano e não avança além do mês atual', () async {
    await load([]);
    final vm = container.read(ofensivaViewModelProvider.notifier);
    for (var i = 0; i < 11; i++) {
      await vm.mesAnterior();
    }
    var s = container.read(ofensivaViewModelProvider).value!;
    expect((s.year, s.month), (2025, 12));
    for (var i = 0; i < 20; i++) {
      await vm.proximoMes();
    }
    s = container.read(ofensivaViewModelProvider).value!;
    expect((s.year, s.month), (2026, 11));
  });
}
