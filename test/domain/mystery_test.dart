import 'package:flutter_test/flutter_test.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_event.dart';

void main() {
  group('mysteryForWeekday', () {
    const expected = {
      DateTime.monday: MysteryType.gozosos,
      DateTime.tuesday: MysteryType.dolorosos,
      DateTime.wednesday: MysteryType.gloriosos,
      DateTime.thursday: MysteryType.luminosos,
      DateTime.friday: MysteryType.dolorosos,
      DateTime.saturday: MysteryType.gozosos,
      DateTime.sunday: MysteryType.gloriosos,
    };
    expected.forEach((day, type) {
      test('dia $day → $type', () => expect(mysteryForWeekday(day), type));
    });
  });

  test('cada tipo tem 5 títulos', () {
    for (final t in MysteryType.values) {
      expect(t.titles, hasLength(5), reason: '$t');
    }
  });

  group('PrayerEvent', () {
    PrayerEvent make(int decade) => PrayerEvent(
          id: 'a',
          mysteryType: MysteryType.gozosos,
          decadeIndex: decade,
          completedAt: DateTime.utc(2026, 11, 28, 12),
          localDate: '2026-11-28',
          tzOffsetMinutes: -180,
        );
    test('decadeIndex 1 e 5 são válidos', () {
      expect(make(1).decadeIndex, 1);
      expect(make(5).decadeIndex, 5);
    });
    test('decadeIndex fora de 1–5 lança ArgumentError', () {
      expect(() => make(0), throwsArgumentError);
      expect(() => make(6), throwsArgumentError);
    });
  });
}
