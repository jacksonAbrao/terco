import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

class PerfilState {
  const PerfilState({required this.themeMode, required this.reminderEnabled, required this.reminderTime});

  final ThemeMode themeMode;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;

  PerfilState copyWith({ThemeMode? themeMode, bool? reminderEnabled, TimeOfDay? reminderTime}) => PerfilState(
        themeMode: themeMode ?? this.themeMode,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
      );
}

const _enabledKey = 'reminder_enabled';
const _timeKey = 'reminder_time'; // "HH:mm"
const _defaultTime = TimeOfDay(hour: 20, minute: 0);

class PerfilViewModel extends AsyncNotifier<PerfilState> {
  @override
  Future<PerfilState> build() async {
    final settings = ref.read(settingsRepositoryProvider);
    final theme = await ref.watch(themeModeProvider.future);
    final enabled = await settings.get(_enabledKey) == 'true';
    final parts = (await settings.get(_timeKey))?.split(':');
    final time = parts?.length == 2
        ? TimeOfDay(hour: int.tryParse(parts![0]) ?? 20, minute: int.tryParse(parts[1]) ?? 0)
        : _defaultTime;
    return PerfilState(themeMode: theme, reminderEnabled: enabled, reminderTime: time);
  }

  Future<void> escolherTema(ThemeMode mode) async {
    await ref.read(themeModeProvider.notifier).setMode(mode);
    await future; // espera o rebuild causado pela mudança do tema
  }

  Future<void> ligarLembrete(TimeOfDay time) async {
    await ref.read(reminderServiceProvider).schedule(time);
    final settings = ref.read(settingsRepositoryProvider);
    await settings.set(_timeKey, '${time.hour}:${time.minute}');
    await settings.set(_enabledKey, 'true');
    state = AsyncData((state.value ?? await future).copyWith(reminderEnabled: true, reminderTime: time));
  }

  Future<void> desligarLembrete() async {
    await ref.read(reminderServiceProvider).cancel();
    await ref.read(settingsRepositoryProvider).set(_enabledKey, 'false');
    state = AsyncData((state.value ?? await future).copyWith(reminderEnabled: false));
  }
}

final perfilViewModelProvider = AsyncNotifierProvider<PerfilViewModel, PerfilState>(PerfilViewModel.new);
