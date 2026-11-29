import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/rosary.dart';
import '../domain/word_timing.dart';

/// Áudio ou tempos ausentes/ilegíveis: a leitura continua só com texto.
class AudioUnavailable implements Exception {
  const AudioUnavailable(this.message);
  final String message;
  @override
  String toString() => 'AudioUnavailable: $message';
}

class PrayerAudioService {
  PrayerAudioService({AssetBundle? bundle, AudioPlayer Function()? playerFactory})
      : _bundle = bundle ?? rootBundle,
        _playerFactory = playerFactory ?? AudioPlayer.new;

  final AssetBundle _bundle;
  final AudioPlayer Function() _playerFactory;
  AudioPlayer? _player;

  AudioPlayer get _p => _player ??= _playerFactory();

  static String audioPath(PrayerKind k) => 'assets/audio/${k.name}.mp3';
  static String timingsPath(PrayerKind k) => 'assets/audio/timings/${k.name}.json';

  Future<List<WordTiming>> timingsFor(PrayerKind kind) async {
    try {
      final raw = await _bundle.loadString(timingsPath(kind));
      return [
        for (final j in jsonDecode(raw) as List)
          WordTiming.fromJson(j as Map<String, dynamic>),
      ];
    } catch (e) {
      throw AudioUnavailable('tempos de ${kind.name}: $e');
    }
  }

  Stream<int> get positionMs => _p.positionStream.map((d) => d.inMilliseconds);

  /// Completa quando a reza termina (ou é pausada).
  Future<void> play(PrayerKind kind) async {
    try {
      await _bundle.load(audioPath(kind)); // falha cedo se o arquivo não existe
      await _p.setAsset(audioPath(kind));
      await _p.play();
    } catch (e) {
      throw AudioUnavailable('áudio de ${kind.name}: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _player?.pause();
    } catch (_) {}
  }

  Future<void> dispose() async => _player?.dispose();
}
