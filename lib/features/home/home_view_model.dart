import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/local_date.dart';
import '../../domain/mystery.dart';
import '../../domain/streak_calculator.dart';
import '../terco/terco_view_model.dart';

enum DayStatus { done, pendingToday, missed, future }

class WeekDay {
  const WeekDay(this.label, this.status);

  final String label;
  final DayStatus status;
}

class HomeState {
  const HomeState({
    required this.today,
    required this.current,
    required this.longest,
    required this.todayPending,
    required this.week,
    required this.mystery,
    required this.decadesDone,
    required this.hasSession,
  });

  final DateTime today;
  final int current;
  final int longest;
  final bool todayPending;

  /// Domingo a sábado da semana de hoje.
  final List<WeekDay> week;
  final MysteryType mystery;
  final int decadesDone;
  final bool hasSession;
}

const _labels = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

class HomeViewModel extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = localDateOf(today);
    final events = await ref.watch(prayerEventsProvider.future);
    final terco = await ref.watch(tercoViewModelProvider.future);
    final streak = calculateStreak(events, today: todayKey);

    final sunday = today.subtract(Duration(days: today.weekday % 7));
    final week = [
      for (var i = 0; i < 7; i++)
        () {
          final day = DateTime(sunday.year, sunday.month, sunday.day + i);
          final key = localDateOf(day);
          final status = streak.prayedDates.contains(key)
              ? DayStatus.done
              : key == todayKey
                  ? DayStatus.pendingToday
                  : day.isAfter(today)
                      ? DayStatus.future
                      : DayStatus.missed;
          return WeekDay(_labels[i], status);
        }(),
    ];

    return HomeState(
      today: today,
      current: streak.current,
      longest: streak.longest,
      todayPending: !streak.prayedDates.contains(todayKey),
      week: week,
      mystery: terco.mystery,
      decadesDone: terco.decadesDone,
      hasSession: terco.hasSession,
    );
  }
}

final homeViewModelProvider = AsyncNotifierProvider<HomeViewModel, HomeState>(HomeViewModel.new);
