class WordTiming {
  const WordTiming(this.text, this.startMs);

  factory WordTiming.fromJson(Map<String, dynamic> json) =>
      WordTiming(json['text'] as String, json['startMs'] as int);

  final String text;
  final int startMs;
}

/// Índice da palavra em destaque; -1 antes da primeira palavra.
int currentWordIndex(List<WordTiming> words, int positionMs) {
  var index = -1;
  for (var i = 0; i < words.length; i++) {
    if (words[i].startMs <= positionMs) {
      index = i;
    } else {
      break;
    }
  }
  return index;
}
