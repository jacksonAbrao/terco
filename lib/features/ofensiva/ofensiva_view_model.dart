import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/local_date.dart';
import '../../domain/streak_calculator.dart';

class OfensivaState {
  const OfensivaState({
    required this.current,
    required this.longest,
    required this.todayPending,
    required this.today,
    required this.year,
    required this.month,
    required this.prayedInMonth,
  });

  final int current;
  final int longest;

  /// Hoje ainda sem oração: aparece tracejado, a sequência de ontem segue viva.
  final bool todayPending;
  final DateTime today;

  /// Mês exibido.
  final int year;
  final int month;

  /// Dias (1–31) rezados no mês exibido.
  final Set<int> prayedInMonth;

  bool get isCurrentMonth => year == today.year && month == today.month;
}

class OfensivaViewModel extends AsyncNotifier<OfensivaState> {
  ({int year, int month})? _shown;

  @override
  Future<OfensivaState> build() async {
    final now = ref.read(clockProvider)();
    final todayKey = localDateOf(now);
    final events = await ref.watch(prayerEventsProvider.future);
    final streak = calculateStreak(events, today: todayKey);

    final shown = _shown ?? (year: now.year, month: now.month);
    final prefix = '${shown.year.toString().padLeft(4, '0')}-${shown.month.toString().padLeft(2, '0')}-';
    return OfensivaState(
      current: streak.current,
      longest: streak.longest,
      todayPending: !streak.prayedDates.contains(todayKey),
      today: DateTime(now.year, now.month, now.day),
      year: shown.year,
      month: shown.month,
      prayedInMonth: {
        for (final d in streak.prayedDates)
          if (d.startsWith(prefix)) int.parse(d.substring(8)),
      },
    );
  }

  Future<void> mesAnterior() async {
    final s = state.value ?? await future;
    final d = DateTime(s.year, s.month - 1);
    _shown = (year: d.year, month: d.month);
    ref.invalidateSelf();
    await future;
  }

  Future<void> proximoMes() async {
    final s = state.value ?? await future;
    if (s.isCurrentMonth) return;
    final d = DateTime(s.year, s.month + 1);
    _shown = (year: d.year, month: d.month);
    ref.invalidateSelf();
    await future;
  }
}

final ofensivaViewModelProvider = AsyncNotifierProvider<OfensivaViewModel, OfensivaState>(OfensivaViewModel.new);
