import 'prayer_event.dart';

class StreakResult {
  const StreakResult({
    required this.current,
    required this.longest,
    required this.prayedDates,
  });

  final int current;
  final int longest;
  final Set<String> prayedDates;
}

int _dayNumber(String localDate) {
  final p = localDate.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]).millisecondsSinceEpoch ~/ 86400000;
}

/// Ofensiva derivada dos eventos, usando só `localDate` (nunca `completedAt`).
/// Datas posteriores a [today] são ignoradas. Se hoje ainda não foi rezado,
/// a sequência que termina ontem continua valendo.
StreakResult calculateStreak(List<PrayerEvent> events, {required String today}) {
  final todayNumber = _dayNumber(today);
  final dates = <String>{
    for (final e in events)
      if (_dayNumber(e.localDate) <= todayNumber) e.localDate,
  };
  if (dates.isEmpty) {
    return const StreakResult(current: 0, longest: 0, prayedDates: {});
  }

  final days = dates.map(_dayNumber).toList()..sort();
  var longest = 1;
  var run = 1;
  for (var i = 1; i < days.length; i++) {
    run = days[i] == days[i - 1] + 1 ? run + 1 : 1;
    if (run > longest) longest = run;
  }

  final last = days.last;
  final current = (last == todayNumber || last == todayNumber - 1) ? run : 0;
  return StreakResult(current: current, longest: longest, prayedDates: dates);
}
