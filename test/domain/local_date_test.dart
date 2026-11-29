import 'package:flutter_test/flutter_test.dart';
import 'package:terco/domain/local_date.dart';

void main() {
  test('formata aaaa-mm-dd com zeros à esquerda', () {
    expect(localDateOf(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
  });
  test('usa o dia local, não o UTC', () {
    expect(localDateOf(DateTime(2026, 11, 28, 0, 1)), '2026-11-28');
  });
}
