import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/app/theme.dart';
import 'package:terco/data/session_repository.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/features/terco/rosary_painter.dart';
import 'package:terco/features/terco/terco_view.dart';

class FakeSessions implements SessionRepository {
  FakeSessions([this.session]);
  PrayerSession? session;
  @override
  Future<void> save(PrayerSession s) async => session = s;
  @override
  Future<PrayerSession?> load({required String today}) async => session;
  @override
  Future<void> clear() async => session = null;
}

Widget app(FakeSessions sessions) => ProviderScope(
      overrides: [
        sessionRepositoryProvider.overrideWithValue(sessions),
        prayerEventsProvider.overrideWith((ref) => Stream.value(<PrayerEvent>[])),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 28, 10)),
      ],
      child: MaterialApp(theme: lightTheme(), home: const TercoView()),
    );

RosaryPainter painterOf(WidgetTester t) => t
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((c) => c.painter)
    .whereType<RosaryPainter>()
    .single;

void main() {
  testWidgets('sem sessão: Começar, 0 de 5 e 55 contas no laço', (tester) async {
    await tester.pumpWidget(app(FakeSessions()));
    await tester.pumpAndSettle();

    expect(find.text('Começar'), findsOneWidget);
    expect(find.textContaining('0 de 5'), findsOneWidget);
    final p = painterOf(tester);
    expect(p.beads, hasLength(55));
    expect(p.beads.where((b) => b.status == BeadStatus.current), hasLength(1));
    expect(p.beads.first.status, BeadStatus.current);
  });

  testWidgets('com sessão: Continuar e a conta atual vem depois das rezadas', (tester) async {
    // 1ª dezena concluída (Glória) + Ó meu Jesus (intro = 7 passos, dezena = 13) + Pai-Nosso + 3 Ave-Marias da 2ª.
    final sessions = FakeSessions(PrayerSession(
        mystery: MysteryType.gozosos, stepIndex: 7 + 12 + 1 + 1 + 3, startedLocalDate: '2026-11-28'));
    await tester.pumpWidget(app(sessions));
    await tester.pumpAndSettle();

    expect(find.text('Continuar'), findsOneWidget);
    expect(find.textContaining('1 de 5'), findsOneWidget);
    final p = painterOf(tester);
    final statuses = p.beads.map((b) => b.status).toList();
    expect(statuses.where((s) => s == BeadStatus.done).length, 11 + 1 + 3);
    expect(statuses.where((s) => s == BeadStatus.current).length, 1);
    expect(statuses[11 + 1 + 3], BeadStatus.current);
  });
}
