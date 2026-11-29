import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/prayer_audio_service.dart';
import '../data/reminder_service.dart';
import '../data/prayer_event_repository.dart';
import '../data/session_repository.dart';
import '../data/settings_repository.dart';

/// Sobrescrito em main() com o banco aberto (e nos testes com banco em memória).
final appDatabaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('appDatabaseProvider não sobrescrito'));

final prayerEventRepositoryProvider = Provider((ref) => PrayerEventRepository(ref.watch(appDatabaseProvider)));
final sessionRepositoryProvider = Provider((ref) => SessionRepository(ref.watch(appDatabaseProvider)));
final settingsRepositoryProvider = Provider((ref) => SettingsRepository(ref.watch(appDatabaseProvider)));
final prayerAudioServiceProvider = Provider((ref) {
  final s = PrayerAudioService();
  ref.onDispose(s.dispose);
  return s;
});

/// Relógio injetável (testes controlam o "agora").
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

const _themeKey = 'theme_mode';

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final raw = await ref.read(settingsRepositoryProvider).get(_themeKey);
    return ThemeMode.values.where((m) => m.name == raw).firstOrNull ?? ThemeMode.system;
  }

  Future<void> setMode(ThemeMode mode) async {
    await ref.read(settingsRepositoryProvider).set(_themeKey, mode.name);
    state = AsyncData(mode);
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

final prayerEventsProvider = StreamProvider((ref) => ref.watch(prayerEventRepositoryProvider).watchAll());

final reminderServiceProvider = Provider<ReminderService>((ref) => LocalReminderService());
