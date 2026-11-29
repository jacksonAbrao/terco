import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/data/prayer_audio_service.dart';
import 'package:terco/domain/rosary.dart';

class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.files);
  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final v = files[key];
    if (v == null) throw FlutterError('asset não encontrado: $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(v)));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('timingsFor lê as palavras do JSON', () async {
    final s = PrayerAudioService(
      bundle: _FakeBundle({
        'assets/audio/timings/gloria.json':
            '[{"text":"Glória","startMs":0},{"text":"ao","startMs":300}]',
      }),
    );
    final w = await s.timingsFor(PrayerKind.gloria);
    expect(w.map((e) => e.text), ['Glória', 'ao']);
    expect(w.last.startMs, 300);
  });

  test('timings ausente lança AudioUnavailable', () async {
    final s = PrayerAudioService(bundle: _FakeBundle({}));
    expect(() => s.timingsFor(PrayerKind.credo), throwsA(isA<AudioUnavailable>()));
  });

  test('play com arquivo de áudio ausente lança AudioUnavailable', () async {
    final s = PrayerAudioService(bundle: _FakeBundle({}));
    expect(() => s.play(PrayerKind.aveMaria), throwsA(isA<AudioUnavailable>()));
  });
}
