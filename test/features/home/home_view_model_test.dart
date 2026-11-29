import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/features/home/home_view_model.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final now = DateTime(2026, 11, 28, 9); // sábado → Gozosos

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

  PrayerEvent ev(String date, {int decade = 1, MysteryType m = MysteryType.gozosos}) => PrayerEvent(
        id: '$date-$decade-${m.name}', mysteryType: m, decadeIndex: decade,
        completedAt: DateTime.utc(2026, 11, 28), localDate: date, tzOffsetMinutes: 0,
      );

  Future<HomeState> load(List<PrayerEvent> events) async {
    for (final e in events) {
      await container.read(prayerEventRepositoryProvider).add(e);
    }
    container.listen(homeViewModelProvider, (_, _) {});
    return container.read(homeViewModelProvider.future);
  }

  test('sem eventos: ofensiva 0, hoje pendente e terço do dia', () async {
    final s = await load([]);
    expect(s.current, 0);
    expect(s.longest, 0);
    expect(s.todayPending, isTrue);
    expect(s.mystery, MysteryType.gozosos);
    expect(s.decadesDone, 0);
    expect(s.hasSession, isFalse);
  });

  test('semana começa no domingo e marca rezados, hoje pendente e dias futuros', () async {
    // Sábado 28: semana de dom 22 a sáb 28. Rezou seg 23 e sex 27.
    final s = await load([ev('2026-11-23'), ev('2026-11-27')]);
    expect(s.week, hasLength(7));
    expect(s.week.map((d) => d.label), ['D', 'S', 'T', 'Q', 'Q', 'S', 'S']);
    expect(s.week.map((d) => d.status), [
      DayStatus.missed, DayStatus.done, DayStatus.missed, DayStatus.missed,
      DayStatus.missed, DayStatus.done, DayStatus.pendingToday,
    ]);
  });

  test('no meio da semana, os dias seguintes são futuros', () async {
    final wed = DateTime(2026, 11, 25, 9);
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => wed),
    ]);
    addTearDown(c.dispose);
    c.listen(homeViewModelProvider, (_, _) {});
    final s = await c.read(homeViewModelProvider.future);
    expect(s.week.map((d) => d.status), [
      DayStatus.missed, DayStatus.missed, DayStatus.missed, DayStatus.pendingToday,
      DayStatus.future, DayStatus.future, DayStatus.future,
    ]);
  });

  test('rezou hoje: ofensiva sobe, hoje feito e dezenas do dia contadas', () async {
    final s = await load([
      ev('2026-11-26'), ev('2026-11-27'),
      ev('2026-11-28'), ev('2026-11-28', decade: 2),
    ]);
    expect(s.current, 3);
    expect(s.todayPending, isFalse);
    expect(s.week.last.status, DayStatus.done);
    expect(s.decadesDone, 2);
  });

  test('rezou até ontem: ofensiva mantida e hoje pendente', () async {
    final s = await load([ev('2026-11-26'), ev('2026-11-27')]);
    expect(s.current, 2);
    expect(s.todayPending, isTrue);
  });
}
