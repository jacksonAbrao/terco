import 'package:flutter_test/flutter_test.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';
import 'package:terco/domain/streak_calculator.dart';

PrayerEvent ev(String localDate, {String time = '12:00:00', int n = 1}) =>
    PrayerEvent(
      id: '$localDate-$time-$n',
      mysteryType: MysteryType.gozosos,
      decadeIndex: n,
      completedAt: DateTime.parse('${localDate}T${time}Z'),
      localDate: localDate,
      tzOffsetMinutes: 0,
    );

void main() {
  const today = '2026-11-28';

  test('sem eventos → 0/0', () {
    final r = calculateStreak([], today: today);
    expect(r.current, 0);
    expect(r.longest, 0);
    expect(r.prayedDates, isEmpty);
  });

  test('vários eventos no mesmo dia contam 1', () {
    final r = calculateStreak(
        [ev(today, n: 1), ev(today, n: 2), ev(today, n: 3)], today: today);
    expect(r.current, 1);
    expect(r.longest, 1);
  });

  test('3 dias seguidos até hoje → 3', () {
    final r = calculateStreak(
        [ev('2026-11-26'), ev('2026-11-27'), ev('2026-11-28')], today: today);
    expect(r.current, 3);
    expect(r.longest, 3);
  });

  test('rezou até ontem e hoje ainda não → mantém 3', () {
    final r = calculateStreak(
        [ev('2026-11-25'), ev('2026-11-26'), ev('2026-11-27')], today: today);
    expect(r.current, 3);
  });

  test('buraco de um dia zera current mas preserva longest', () {
    final r = calculateStreak(
        [ev('2026-11-20'), ev('2026-11-21'), ev('2026-11-22'), ev('2026-11-26')],
        today: today);
    expect(r.current, 0);
    expect(r.longest, 3);
  });

  test('evento com data futura é ignorado', () {
    final r = calculateStreak([ev('2026-11-27'), ev('2026-12-05')], today: today);
    expect(r.current, 1);
    expect(r.longest, 1);
    expect(r.prayedDates, {'2026-11-27'});
  });

  test('23:59 e 00:01 em dias seguidos são dois dias (usa localDate)', () {
    final r = calculateStreak(
        [ev('2026-11-27', time: '23:59:00'), ev('2026-11-28', time: '00:01:00')],
        today: today);
    expect(r.current, 2);
  });

  test('completedAt é ignorado: mesmo instante UTC, localDates diferentes', () {
    final a = PrayerEvent(
        id: 'a', mysteryType: MysteryType.gozosos, decadeIndex: 1,
        completedAt: DateTime.utc(2026, 11, 28, 2), localDate: '2026-11-27',
        tzOffsetMinutes: -180);
    final r = calculateStreak([a], today: today);
    expect(r.prayedDates, {'2026-11-27'});
  });

  test('ordem de entrada não importa e mês/ano viram corretamente', () {
    final r = calculateStreak(
        [ev('2026-12-01'), ev('2026-11-30'), ev('2026-11-29')],
        today: '2026-12-01');
    expect(r.current, 3);
  });
}
