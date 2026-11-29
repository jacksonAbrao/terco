import 'package:flutter_test/flutter_test.dart';
import 'package:terco/domain/word_timing.dart';

void main() {
  const words = [
    WordTiming('Ave', 500),
    WordTiming('Maria', 1000),
    WordTiming('cheia', 1500),
  ];

  test('antes da 1ª palavra → -1', () => expect(currentWordIndex(words, 499), -1));
  test('exatamente em startMs → essa palavra', () {
    expect(currentWordIndex(words, 500), 0);
    expect(currentWordIndex(words, 1000), 1);
  });
  test('entre palavras → a última iniciada', () => expect(currentWordIndex(words, 1499), 1));
  test('depois da última → última', () => expect(currentWordIndex(words, 99999), 2));
  test('lista vazia → -1', () => expect(currentWordIndex(const [], 100), -1));
  test('fromJson lê text e startMs', () {
    final w = WordTiming.fromJson({'text': 'Amém', 'startMs': 42});
    expect(w.text, 'Amém');
    expect(w.startMs, 42);
  });
}
