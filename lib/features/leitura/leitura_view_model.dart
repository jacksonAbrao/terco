import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../data/prayer_audio_service.dart';
import '../../data/session_repository.dart';
import '../../domain/local_date.dart';
import '../../domain/mystery.dart';
import '../../domain/prayer_event.dart';
import '../../domain/prayer_texts.dart';
import '../../domain/rosary.dart';
import '../../domain/word_timing.dart';

class LeituraState {
  const LeituraState({
    required this.mystery,
    required this.stepIndex,
    required this.kind,
    required this.decade,
    required this.words,
    required this.highlighted,
    required this.playing,
    required this.audioAvailable,
    required this.finished,
  });

  final MysteryType mystery;

  /// Passos concluídos; o passo atual é `buildRosary()[stepIndex]`.
  final int stepIndex;
  final PrayerKind kind;
  final int? decade;
  final List<WordTiming> words;

  /// Índice da palavra em destaque (-1 = nenhuma).
  final int highlighted;
  final bool playing;
  final bool audioAvailable;
  final bool finished;

  LeituraState copyWith({
    int? stepIndex,
    PrayerKind? kind,
    int? decade,
    bool clearDecade = false,
    List<WordTiming>? words,
    int? highlighted,
    bool? playing,
    bool? audioAvailable,
    bool? finished,
  }) =>
      LeituraState(
        mystery: mystery,
        stepIndex: stepIndex ?? this.stepIndex,
        kind: kind ?? this.kind,
        decade: clearDecade ? null : (decade ?? this.decade),
        words: words ?? this.words,
        highlighted: highlighted ?? this.highlighted,
        playing: playing ?? this.playing,
        audioAvailable: audioAvailable ?? this.audioAvailable,
        finished: finished ?? this.finished,
      );
}

List<WordTiming> _textOnly(PrayerKind k) =>
    [for (final w in prayerTexts[k]!.split(' ')) WordTiming(w, 0)];

class LeituraViewModel extends AsyncNotifier<LeituraState> {
  final _steps = buildRosary();
  StreamSubscription<int>? _positionSub;
  bool _playing = false;

  @override
  Future<LeituraState> build() async {
    final now = ref.read(clockProvider)();
    final today = localDateOf(now);
    final sessions = ref.read(sessionRepositoryProvider);
    var session = await sessions.load(today: today);
    if (session == null) {
      session = PrayerSession(mystery: mysteryForWeekday(now.weekday), stepIndex: 0, startedLocalDate: today);
      await sessions.save(session);
    }

    final audio = ref.read(prayerAudioServiceProvider);
    _positionSub = audio.positionMs.listen(_onPosition, onError: (Object _) {});
    ref.onDispose(() {
      _playing = false;
      _positionSub?.cancel();
      audio.pause();
    });

    final index = session.stepIndex.clamp(0, _steps.length - 1);
    final step = _steps[index];
    final timings = await _timings(step.kind);
    return LeituraState(
      mystery: session.mystery,
      stepIndex: index,
      kind: step.kind,
      decade: step.decade,
      words: timings ?? _textOnly(step.kind),
      highlighted: -1,
      playing: false,
      audioAvailable: timings != null,
      finished: false,
    );
  }

  Future<List<WordTiming>?> _timings(PrayerKind kind) async {
    try {
      return await ref.read(prayerAudioServiceProvider).timingsFor(kind);
    } on AudioUnavailable {
      return null;
    }
  }

  void _onPosition(int ms) {
    final s = state.value;
    if (s == null || !s.audioAvailable) return;
    final i = currentWordIndex(s.words, ms);
    if (i != s.highlighted) state = AsyncData(s.copyWith(highlighted: i));
  }

  /// Conclui o passo atual. Concluir o Glória de uma dezena grava o evento.
  Future<void> avancar() async {
    final s = state.value;
    if (s == null || s.finished) return;
    final now = ref.read(clockProvider)();
    final done = _steps[s.stepIndex];

    if (done.kind == PrayerKind.gloria && done.decade != null) {
      await ref.read(prayerEventRepositoryProvider).add(PrayerEvent(
            id: const Uuid().v4(),
            mysteryType: s.mystery,
            decadeIndex: done.decade!,
            completedAt: now.toUtc(),
            localDate: localDateOf(now),
            tzOffsetMinutes: now.timeZoneOffset.inMinutes,
          ));
    }

    final next = s.stepIndex + 1;
    final sessions = ref.read(sessionRepositoryProvider);
    if (next >= _steps.length) {
      _playing = false;
      await sessions.clear();
      state = AsyncData(s.copyWith(stepIndex: _steps.length, playing: false, finished: true, highlighted: -1));
      return;
    }

    await sessions.save(PrayerSession(
      mystery: s.mystery,
      stepIndex: next,
      startedLocalDate: localDateOf(now),
    ));
    final step = _steps[next];
    final timings = await _timings(step.kind);
    state = AsyncData(s.copyWith(
      stepIndex: next,
      kind: step.kind,
      decade: step.decade,
      clearDecade: step.decade == null,
      words: timings ?? _textOnly(step.kind),
      highlighted: -1,
      audioAvailable: s.audioAvailable && timings != null,
    ));
  }

  /// Avanço pedido pela pessoa: interrompe a voz do passo atual antes de avançar,
  /// para que o laço de [tocar] não conclua o passo seguinte por conta própria.
  Future<void> avancarManual() async {
    if (_playing) {
      _playing = false;
      await ref.read(prayerAudioServiceProvider).pause();
    }
    await avancar();
  }

  /// Reproduz a voz e avança sozinho; para ao pausar, ao terminar ou se o áudio falhar.
  Future<void> tocar() async {
    final first = state.value;
    if (first == null || first.finished || _playing) return;
    _playing = true;
    state = AsyncData(first.copyWith(playing: true));
    final audio = ref.read(prayerAudioServiceProvider);
    try {
      while (_playing) {
        final s = state.value!;
        if (s.finished) break;
        await audio.play(s.kind);
        if (!_playing) break; // pausado: não conta como oração concluída
        await avancar();
      }
    } on AudioUnavailable {
      state = AsyncData(state.value!.copyWith(audioAvailable: false, highlighted: -1));
    } finally {
      _playing = false;
      final s = state.value;
      if (s != null) state = AsyncData(s.copyWith(playing: false));
    }
  }

  /// Para a voz e guarda onde parou (a tela volta ao terço).
  Future<void> pausar() async {
    _playing = false;
    final s = state.value;
    if (s == null) return;
    await ref.read(prayerAudioServiceProvider).pause();
    if (!s.finished) {
      await ref.read(sessionRepositoryProvider).save(PrayerSession(
            mystery: s.mystery,
            stepIndex: s.stepIndex,
            startedLocalDate: localDateOf(ref.read(clockProvider)()),
          ));
    }
    state = AsyncData(s.copyWith(playing: false));
  }
}

final leituraViewModelProvider = AsyncNotifierProvider<LeituraViewModel, LeituraState>(LeituraViewModel.new);
