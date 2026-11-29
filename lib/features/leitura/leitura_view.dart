import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/prayer_texts.dart';
import 'leitura_view_model.dart';

class LeituraView extends ConsumerWidget {
  const LeituraView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(leituraViewModelProvider);
    final vm = ref.read(leituraViewModelProvider.notifier);

    Future<void> voltar() async {
      await vm.pausar();
      if (context.mounted) context.go('/terco');
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) voltar();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), tooltip: 'Pausar', onPressed: voltar),
          title: const Text('Leitura'),
        ),
        body: SafeArea(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Não foi possível abrir a leitura.\n$e')),
            data: (s) => s.finished
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Terço concluído. Amém.', style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 16),
                        FilledButton(onPressed: () => context.go('/terco'), child: const Text('Voltar')),
                      ],
                    ),
                  )
                : _Reading(state: s, vm: vm),
          ),
        ),
      ),
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({required this.state, required this.vm});

  final LeituraState state;
  final LeituraViewModel vm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final decadeColors = theme.extension<DecadeColors>()!.colors;
    final accent = state.decade == null ? theme.colorScheme.primary : decadeColors[state.decade! - 1];
    final base = theme.textTheme.headlineSmall!.copyWith(height: 1.5);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(prayerTitles[state.kind]!, style: theme.textTheme.titleLarge?.copyWith(color: accent)),
          if (state.decade != null)
            Text('${state.decade}ª dezena · ${state.mystery.titles[state.decade! - 1]}',
                style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Text.rich(TextSpan(children: [
                for (var i = 0; i < state.words.length; i++)
                  TextSpan(
                    text: '${state.words[i].text} ',
                    style: i == state.highlighted
                        ? base.copyWith(color: accent, fontWeight: FontWeight.w700)
                        : base,
                  ),
              ])),
            ),
          ),
          if (!state.audioAvailable)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Sem voz neste momento — reze acompanhando o texto.',
                  style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            ),
          Row(
            children: [
              if (state.audioAvailable)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: state.playing ? vm.pausar : vm.tocar,
                    icon: Icon(state.playing ? Icons.pause : Icons.play_arrow),
                    label: Text(state.playing ? 'Pausar voz' : 'Ouvir'),
                  ),
                ),
              if (state.audioAvailable) const SizedBox(width: 12),
              Expanded(
                child: FilledButton(onPressed: vm.avancarManual, child: const Text('Rezei · avançar')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
