import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/data/session_repository.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/domain/rosary.dart';
import 'package:terco/features/terco/terco_view_model.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  // 2026-11-28 é sábado → Gozosos.
  final now = DateTime(2026, 11, 28, 10);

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

  // Riverpod 3 pausa providers sem ouvinte; read() sozinho não conta.
  Future<TercoState> load() {
    container.listen(tercoViewModelProvider, (_, _) {});
    return container.read(tercoViewModelProvider.future);
  }

  PrayerEvent event(String id, MysteryType m, int decade, {String date = '2026-11-28'}) => PrayerEvent(
        id: id, mysteryType: m, decadeIndex: decade,
        completedAt: DateTime.utc(2026, 11, 28, 13),
        localDate: date, tzOffsetMinutes: -180,
      );

  test('sem sessão: Começar, mistério do dia e 0 de 5', () async {
    final s = await load();
    expect(s.hasSession, isFalse);
    expect(s.mystery, MysteryType.gozosos);
    expect(s.decadesDone, 0);
    expect(s.beadsInCurrent, 0);
  });

  test('com sessão salva: Continuar e contas até onde parou', () async {
    final steps = buildRosary();
    // Concluiu a 1ª dezena (Glória) e mais Pai-Nosso + 4 Ave-Marias da 2ª.
    final i = steps.indexWhere((s) => s.kind == PrayerKind.gloria && s.decade == 1);
    final stepIndex = i + 1 + 1 /* ojesus */ + 1 /* pai-nosso */ + 4;
    await container.read(sessionRepositoryProvider).save(PrayerSession(
        mystery: MysteryType.dolorosos, stepIndex: stepIndex, startedLocalDate: '2026-11-28'));

    final s = await load();
    expect(s.hasSession, isTrue);
    expect(s.mystery, MysteryType.dolorosos, reason: 'a sessão manda no mistério');
    expect(s.decadesDone, 1);
    expect(s.beadsInCurrent, 4);
  });

  test('escolherMisterio troca o conjunto sem sessão e preserva eventos gravados', () async {
    final repo = container.read(prayerEventRepositoryProvider);
    await repo.add(event('e1', MysteryType.gozosos, 1));
    await load();

    await container.read(tercoViewModelProvider.notifier).escolherMisterio(MysteryType.luminosos);
    final s = container.read(tercoViewModelProvider).value!;
    expect(s.mystery, MysteryType.luminosos);
    expect(s.decadesDone, 0, reason: 'a dezena de hoje era de outro conjunto');

    final saved = await repo.watchAll().first;
    expect(saved.single.mysteryType, MysteryType.gozosos);
  });

  test('escolherMisterio é ignorado com sessão em andamento', () async {
    await container.read(sessionRepositoryProvider).save(PrayerSession(
        mystery: MysteryType.gozosos, stepIndex: 5, startedLocalDate: '2026-11-28'));
    await load();
    await container.read(tercoViewModelProvider.notifier).escolherMisterio(MysteryType.luminosos);
    expect(container.read(tercoViewModelProvider).value!.mystery, MysteryType.gozosos);
  });

  test('sem sessão, dezenas rezadas hoje do conjunto aparecem como feitas', () async {
    final repo = container.read(prayerEventRepositoryProvider);
    await repo.add(event('e1', MysteryType.gozosos, 1));
    await repo.add(event('e2', MysteryType.gozosos, 2));
    await repo.add(event('e3', MysteryType.gozosos, 2)); // mesma dezena de novo
    await repo.add(event('e4', MysteryType.gozosos, 3, date: '2026-11-27')); // ontem
    final s = await load();
    expect(s.decadesDone, 2);
  });

  test('iniciar cria a sessão do dia com o mistério atual', () async {
    await load();
    await container.read(tercoViewModelProvider.notifier).iniciar();
    final saved = await container.read(sessionRepositoryProvider).load(today: '2026-11-28');
    expect(saved?.mystery, MysteryType.gozosos);
    expect(saved?.stepIndex, 0);
    expect(container.read(tercoViewModelProvider).value!.hasSession, isTrue);
  });
}
