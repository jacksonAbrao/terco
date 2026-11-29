import 'mystery.dart';

class PrayerEvent {
  PrayerEvent({
    required this.id,
    required this.mysteryType,
    required this.decadeIndex,
    required this.completedAt,
    required this.localDate,
    required this.tzOffsetMinutes,
  }) {
    if (decadeIndex < 1 || decadeIndex > 5) {
      throw ArgumentError.value(decadeIndex, 'decadeIndex', 'deve estar entre 1 e 5');
    }
  }

  final String id;
  final MysteryType mysteryType;
  final int decadeIndex;
  final DateTime completedAt; // UTC
  final String localDate; // aaaa-mm-dd
  final int tzOffsetMinutes;
}
