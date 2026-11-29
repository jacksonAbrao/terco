import 'package:flutter_test/flutter_test.dart';
import 'package:terco/domain/rosary.dart';

void main() {
  final steps = buildRosary();
  int count(PrayerKind k, {int? decade}) => steps
      .where((s) => s.kind == k && (decade == null || s.decade == decade))
      .length;

  test('3 Ave-Marias iniciais + 50 nas dezenas = 53', () {
    expect(count(PrayerKind.aveMaria), 53);
    expect(steps.where((s) => s.kind == PrayerKind.aveMaria && s.decade == null).length, 3);
    expect(steps.where((s) => s.kind == PrayerKind.aveMaria && s.decade != null).length, 50);
  });

  test('cada dezena tem 1 Pai-Nosso, 10 Ave-Marias e 1 Glória', () {
    for (var d = 1; d <= 5; d++) {
      expect(count(PrayerKind.paiNosso, decade: d), 1, reason: 'dezena $d');
      expect(count(PrayerKind.aveMaria, decade: d), 10, reason: 'dezena $d');
      expect(count(PrayerKind.gloria, decade: d), 1, reason: 'dezena $d');
    }
  });

  test('progressAt(0) = 0 dezenas', () {
    final p = progressAt(0);
    expect(p.decadesDone, 0);
    expect(p.stepsInDecade, 0);
  });

  test('ao concluir o Glória da 2ª dezena, decadesDone == 2', () {
    final i = steps.indexWhere((s) => s.kind == PrayerKind.gloria && s.decade == 2);
    expect(progressAt(i).decadesDone, 1, reason: 'ainda no Glória');
    expect(progressAt(i + 1).decadesDone, 2);
    expect(progressAt(i + 1).stepsInDecade, 0);
  });

  test('progressAt no fim do terço = 5 dezenas', () {
    expect(progressAt(steps.length).decadesDone, 5);
  });
}
