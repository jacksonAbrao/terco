import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/app/theme.dart';
import 'package:terco/data/db/app_database.dart';

void main() {
  test('tema escuro define as 5 cores de dezena', () {
    expect(darkTheme().extension<DecadeColors>()!.colors, const [
      Color(0xFF6F8CFF), Color(0xFF5FD0A0), Color(0xFFFFB23E), Color(0xFFEE8CCB), Color(0xFFB79CFF),
    ]);
  });

  test('tema claro define as 5 cores de dezena', () {
    expect(lightTheme().extension<DecadeColors>()!.colors, const [
      Color(0xFF2F4FB3), Color(0xFF1F9D6E), Color(0xFFD98400), Color(0xFFC2418F), Color(0xFF7A52D6),
    ]);
  });

  test('ThemeMode escolhido persiste entre execuções', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    ProviderContainer make() => ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);

    final a = make();
    expect(await a.read(themeModeProvider.future), ThemeMode.system);
    await a.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
    expect(a.read(themeModeProvider).value, ThemeMode.dark);
    a.dispose();

    final b = make();
    addTearDown(b.dispose);
    expect(await b.read(themeModeProvider.future), ThemeMode.dark);
  });
}
