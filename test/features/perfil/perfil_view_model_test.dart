import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:terco/app/providers.dart';
import 'package:terco/data/db/app_database.dart';
import 'package:terco/data/reminder_service.dart';
import 'package:terco/features/perfil/perfil_view_model.dart';

class FakeReminder implements ReminderService {
  final calls = <String>[];
  @override
  Future<void> schedule(TimeOfDay t) async => calls.add('schedule ${t.hour}:${t.minute}');
  @override
  Future<void> cancel() async => calls.add('cancel');
}

void main() {
  late AppDatabase db;
  late FakeReminder reminder;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    reminder = FakeReminder();
  });
  tearDown(() => db.close());

  ProviderContainer make() {
    final c = ProviderContainer(overrides: [
      appDatabaseProvider.overrideWithValue(db),
      reminderServiceProvider.overrideWithValue(reminder),
    ]);
    addTearDown(c.dispose);
    c.listen(perfilViewModelProvider, (_, _) {});
    c.listen(themeModeProvider, (_, _) {});
    return c;
  }

  test('estado inicial: tema do sistema e lembrete desligado', () async {
    final s = await make().read(perfilViewModelProvider.future);
    expect(s.themeMode, ThemeMode.system);
    expect(s.reminderEnabled, isFalse);
  });

  test('escolher tema atualiza themeModeProvider', () async {
    final c = make();
    await c.read(perfilViewModelProvider.future);
    await c.read(perfilViewModelProvider.notifier).escolherTema(ThemeMode.dark);
    expect(c.read(themeModeProvider).value, ThemeMode.dark);
    expect(c.read(perfilViewModelProvider).value!.themeMode, ThemeMode.dark);
  });

  test('ligar o lembrete chama schedule com o horário e desligar chama cancel', () async {
    final c = make();
    await c.read(perfilViewModelProvider.future);
    final vm = c.read(perfilViewModelProvider.notifier);

    await vm.ligarLembrete(const TimeOfDay(hour: 20, minute: 30));
    expect(reminder.calls, ['schedule 20:30']);
    var s = c.read(perfilViewModelProvider).value!;
    expect(s.reminderEnabled, isTrue);
    expect(s.reminderTime, const TimeOfDay(hour: 20, minute: 30));

    await vm.desligarLembrete();
    expect(reminder.calls, ['schedule 20:30', 'cancel']);
    expect(c.read(perfilViewModelProvider).value!.reminderEnabled, isFalse);
  });

  test('lembrete ligado persiste entre execuções', () async {
    final c1 = make();
    await c1.read(perfilViewModelProvider.future);
    await c1.read(perfilViewModelProvider.notifier).ligarLembrete(const TimeOfDay(hour: 7, minute: 5));
    final s = await make().read(perfilViewModelProvider.future);
    expect(s.reminderEnabled, isTrue);
    expect(s.reminderTime, const TimeOfDay(hour: 7, minute: 5));
  });
}
