import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/app/theme.dart';
import 'package:terco/data/session_repository.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/features/home/home_view.dart';

class FakeSessions implements SessionRepository {
  @override
  Future<void> save(PrayerSession s) async {}
  @override
  Future<PrayerSession?> load({required String today}) async => null;
  @override
  Future<void> clear() async {}
}

PrayerEvent ev(String date, int decade) => PrayerEvent(
      id: '$date-$decade', mysteryType: MysteryType.gozosos, decadeIndex: decade,
      completedAt: DateTime.utc(2026, 11, 28), localDate: date, tzOffsetMinutes: 0,
    );

Widget app(List<PrayerEvent> events) => ProviderScope(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(FakeSessions()),
        prayerEventsProvider.overrideWith((ref) => Stream.value(events)),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 28, 10)),
      ],
      child: MaterialApp(theme: darkTheme(), home: const HomeView()),
    );

void main() {
  testWidgets('hoje pendente: aviso de ofensiva em risco e botão Começar', (tester) async {
    await tester.pumpWidget(app([ev('2026-11-26', 1), ev('2026-11-27', 1)]));
    await tester.pumpAndSettle();

    expect(find.text('Sábado, 28 de novembro'), findsOneWidget);
    expect(find.text('dias seguidos'), findsOneWidget);
    expect(find.textContaining('termina hoje à meia-noite'), findsOneWidget);
    expect(find.text('Começar o terço'), findsOneWidget);
    expect(find.text('0 de 5 dezenas'), findsOneWidget);
    expect(find.text('Mistérios Gozosos'), findsOneWidget);
  });

  testWidgets('rezou hoje: ofensiva garantida e botão Continuar', (tester) async {
    await tester.pumpWidget(app([ev('2026-11-27', 1), ev('2026-11-28', 1), ev('2026-11-28', 2)]));
    await tester.pumpAndSettle();

    expect(find.textContaining('Ofensiva de hoje garantida'), findsOneWidget);
    expect(find.text('Continuar o terço'), findsOneWidget);
    expect(find.text('2 de 5 dezenas'), findsOneWidget);
    expect(find.textContaining('3ª dezena'), findsOneWidget);
  });
}
