import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lib/domain não importa flutter, drift nem supabase', () {
    final dir = Directory('lib/domain');
    expect(dir.existsSync(), isTrue, reason: 'lib/domain deve existir');
    final files = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);

    final forbidden = RegExp(
      r'''^\s*(import|export)\s+['"]package:(flutter|drift|supabase)[^'"]*['"]''',
      multiLine: true,
    );
    final offenders = [
      for (final f in files)
        if (forbidden.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(offenders, isEmpty, reason: 'imports proibidos em: $offenders');
  });
}
