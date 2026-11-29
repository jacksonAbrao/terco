import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'perfil_view_model.dart';

class PerfilView extends ConsumerWidget {
  const PerfilView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(perfilViewModelProvider);
    final vm = ref.read(perfilViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Não foi possível carregar o perfil.\n$e')),
          data: (s) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Aparência', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Sistema')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Claro')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Escuro')),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => vm.escolherTema(v.first),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Lembrete diário'),
                subtitle: Text(s.reminderEnabled ? 'Todo dia às ${s.reminderTime.format(context)}' : 'Desligado'),
                value: s.reminderEnabled,
                onChanged: (on) async {
                  if (!on) return vm.desligarLembrete();
                  final t = await showTimePicker(context: context, initialTime: s.reminderTime);
                  if (t != null) await vm.ligarLembrete(t);
                },
              ),
              if (s.reminderEnabled)
                TextButton(
                  onPressed: () async {
                    final t = await showTimePicker(context: context, initialTime: s.reminderTime);
                    if (t != null) await vm.ligarLembrete(t);
                  },
                  child: const Text('Mudar horário'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
