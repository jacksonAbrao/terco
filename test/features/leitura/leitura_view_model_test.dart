import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/data/prayer_audio_service.dart';
import 'package:terco/data/session_repository.dart';
import 'package:terco/domain/local_date.dart';
import 'package:terco/domain/mystery.dart';
import 'package:terco/domain/prayer_texts.dart';
import 'package:terco/domain/rosary.dart';
import 'package:terco/domain/word_timing.dart';
import 'package:terco/features/leitura/leitura_view_model.dart';

class FakeAudio implements PrayerAudioService {
  FakeAudio({this.timingsOk = true, this.playsBeforeFailing});

  final bool timingsOk;

  /// Quantas reproduções completam antes de falhar com AudioUnavailable (null = nunca falha).
  final int? playsBeforeFailing;
  int plays = 0;
  final positions = StreamController<int>.broadcast();

  /// Se definido, play() fica pendente até este completer (simula a voz tocando).
  Completer<void>? gate;

  @override
  Future<List<WordTiming>> timingsFor(PrayerKind kind) async {
    if (!timingsOk) throw const AudioUnavailable('sem tempos');
    return const [WordTiming('Ave', 0), WordTiming('Maria', 500)];
  }

  @override
  Stream<int> get positionMs => positions.stream;

  @override
  Future<void> play(PrayerKind kind) async {
    if (playsBeforeFailing != null && plays >= playsBeforeFailing!) {
      throw const AudioUnavailable('sem áudio');
    }
    plays++;
    await gate?.future;
  }

  @override
  Future<void> pause() async {
    final g = gate;
    if (g != null && !g.isCompleted) g.complete(); // play() de verdade termina ao pausar
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  late AppDatabase db;
  final now = DateTime(2026, 11, 28, 23, 59); // sábado → Gozosos
  final today = localDateOf(now);

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  ProviderContainer make(FakeAudio audio) {
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => now),
      prayerAudioServiceProvider.overrideWithValue(audio),
    ]);
    addTearDown(c.dispose);
    c.listen(leituraViewModelProvider, (_, _) {});
    return c;
  }

  Future<void> advance(ProviderContainer c, int n) async {
    await c.read(leituraViewModelProvider.future);
    for (var i = 0; i < n; i++) {
      await c.read(leituraViewModelProvider.notifier).avancar();
    }
  }

  // 7 passos de introdução + 1ª dezena (Pai-Nosso, 10 Ave-Marias, Glória) = 19.
  const gloria1 = 19;

  test('concluir a Glória da 1ª dezena grava exatamente 1 evento com data e fuso', () async {
    final c = make(FakeAudio());
    await advance(c, gloria1 - 1);
    expect(await c.read(prayerEventRepositoryProvider).watchAll().first, isEmpty);

    await advance(c, 1);
    final events = await c.read(prayerEventRepositoryProvider).watchAll().first;
    expect(events, hasLength(1));
    final e = events.single;
    expect(e.decadeIndex, 1);
    expect(e.mysteryType, MysteryType.gozosos);
    expect(e.localDate, today);
    expect(e.tzOffsetMinutes, now.timeZoneOffset.inMinutes);
    expect(e.completedAt, now.toUtc());
    expect(e.id, isNotEmpty);
  });

  test('Ave-Marias soltas e Glória da introdução não gravam evento', () async {
    final c = make(FakeAudio());
    await advance(c, 7);
    expect(await c.read(prayerEventRepositoryProvider).watchAll().first, isEmpty);
  });

  test('sair no meio da dezena não grava nada e salva a sessão', () async {
    final c = make(FakeAudio());
    await advance(c, 12);
    await c.read(leituraViewModelProvider.notifier).pausar();
    expect(await c.read(prayerEventRepositoryProvider).watchAll().first, isEmpty);
    final s = await SessionRepository(db).load(today: today);
    expect(s?.stepIndex, 12);
  });

  test('pausar e retomar não grava de novo', () async {
    final c1 = make(FakeAudio());
    await advance(c1, gloria1);
    await c1.read(leituraViewModelProvider.notifier).pausar();
    final c2 = make(FakeAudio());
    await c2.read(leituraViewModelProvider.future);
    await c2.read(leituraViewModelProvider.notifier).pausar();
    expect(await c2.read(prayerEventRepositoryProvider).watchAll().first, hasLength(1));
    expect((await c2.read(leituraViewModelProvider.future)).stepIndex, gloria1);
  });

  test('áudio indisponível mantém o texto e o avanço manual funciona', () async {
    final c = make(FakeAudio(timingsOk: false, playsBeforeFailing: 0));
    final s0 = await c.read(leituraViewModelProvider.future);
    expect(s0.kind, PrayerKind.sinalDaCruz);
    expect(s0.words.map((w) => w.text).join(' '), prayerTexts[PrayerKind.sinalDaCruz]);

    await c.read(leituraViewModelProvider.notifier).tocar();
    var s = c.read(leituraViewModelProvider).value!;
    expect(s.audioAvailable, isFalse);
    expect(s.playing, isFalse);
    expect(s.stepIndex, 0);

    await c.read(leituraViewModelProvider.notifier).avancar();
    s = c.read(leituraViewModelProvider).value!;
    expect(s.stepIndex, 1);
    expect(s.kind, PrayerKind.credo);
    expect(s.words, isNotEmpty);
  });

  test('tocar avança sozinho ao fim de cada oração e para quando o áudio falha', () async {
    final c = make(FakeAudio(playsBeforeFailing: 2));
    await c.read(leituraViewModelProvider.future);
    await c.read(leituraViewModelProvider.notifier).tocar();
    final s = c.read(leituraViewModelProvider).value!;
    expect(s.stepIndex, 2);
    expect(s.audioAvailable, isFalse);
  });

  test('a posição do áudio destaca a palavra', () async {
    final audio = FakeAudio();
    final c = make(audio);
    await c.read(leituraViewModelProvider.future);
    audio.positions.add(600);
    await Future<void>.delayed(Duration.zero);
    expect(c.read(leituraViewModelProvider).value!.highlighted, 1);
  });

  test('concluir o terço limpa a sessão e marca finished', () async {
    final c = make(FakeAudio());
    await advance(c, buildRosary().length);
    expect(c.read(leituraViewModelProvider).value!.finished, isTrue);
    expect(await SessionRepository(db).load(today: today), isNull);
    expect(await c.read(prayerEventRepositoryProvider).watchAll().first, hasLength(5));
  });

  test('avanço manual durante a voz não pula uma oração', () async {
    final audio = FakeAudio()..gate = Completer<void>();
    final c = make(audio);
    await c.read(leituraViewModelProvider.future);
    final vm = c.read(leituraViewModelProvider.notifier);

    final playing = vm.tocar(); // voz do passo 0 em andamento
    await Future<void>.delayed(Duration.zero);
    await vm.avancarManual();
    await playing;

    final s = c.read(leituraViewModelProvider).value!;
    expect(s.stepIndex, 1, reason: 'só o avanço manual conta');
    expect(s.playing, isFalse);
  });

  test('erro no stream de posição não derruba a leitura', () async {
    final audio = FakeAudio();
    final c = make(audio);
    await c.read(leituraViewModelProvider.future);
    audio.positions.addError(StateError('player falhou'));
    await Future<void>.delayed(Duration.zero);
    expect(c.read(leituraViewModelProvider).hasValue, isTrue);
  });
}
