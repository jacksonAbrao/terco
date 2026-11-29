import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/session_repository.dart';
import '../../domain/local_date.dart';
import '../../domain/mystery.dart';
import '../../domain/rosary.dart';

class TercoState {
  const TercoState({
    required this.mystery,
    required this.decadesDone,
    required this.beadsInCurrent,
    required this.hasSession,
  });

  final MysteryType mystery;
  final int decadesDone;

  /// Ave-Marias já rezadas na dezena atual (0–10).
  final int beadsInCurrent;
  final bool hasSession;
}

class TercoViewModel extends AsyncNotifier<TercoState> {
  MysteryType? _chosen;

  @override
  Future<TercoState> build() async {
    final now = ref.read(clockProvider)();
    final today = localDateOf(now);
    final events = await ref.watch(prayerEventsProvider.future);
    final session = await ref.read(sessionRepositoryProvider).load(today: today);

    if (session != null) {
      final steps = buildRosary();
      final progress = progressAt(session.stepIndex);
      final current = progress.decadesDone + 1;
      var beads = 0;
      for (var i = 0; i < session.stepIndex && i < steps.length; i++) {
        if (steps[i].kind == PrayerKind.aveMaria && steps[i].decade == current) beads++;
      }
      return TercoState(
        mystery: session.mystery,
        decadesDone: progress.decadesDone,
        beadsInCurrent: beads,
        hasSession: true,
      );
    }

    final mystery = _chosen ?? mysteryForWeekday(now.weekday);
    final doneToday = {
      for (final e in events)
        if (e.localDate == today && e.mysteryType == mystery) e.decadeIndex,
    };
    return TercoState(
      mystery: mystery,
      decadesDone: doneToday.length,
      beadsInCurrent: 0,
      hasSession: false,
    );
  }

  Future<void> escolherMisterio(MysteryType m) async {
    if (state.value?.hasSession ?? false) return;
    _chosen = m;
    ref.invalidateSelf();
    await future;
  }

  /// Cria a sessão do dia se ainda não existe; chamado por "Começar".
  Future<void> iniciar() async {
    final s = state.value ?? await future;
    if (s.hasSession) return;
    await ref.read(sessionRepositoryProvider).save(PrayerSession(
          mystery: s.mystery,
          stepIndex: 0,
          startedLocalDate: localDateOf(ref.read(clockProvider)()),
        ));
    ref.invalidateSelf();
    await future;
  }
}

final tercoViewModelProvider = AsyncNotifierProvider<TercoViewModel, TercoState>(TercoViewModel.new);
