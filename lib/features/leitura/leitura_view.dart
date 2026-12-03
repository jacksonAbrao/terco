import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/prayer_texts.dart';
import '../../domain/rosary.dart';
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
          if (decadeBeadsAt(state.stepIndex) case final beads?) ...[
            const SizedBox(height: 16),
            _DecadeBeadsStrip(beads: beads, color: accent, pendingColor: theme.colorScheme.surfaceContainerHighest),
          ],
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

/// As 10 Ave-Marias da dezena: rezadas e atual na cor da dezena (a atual com anel de destaque),
/// as demais em cor neutra.
class _DecadeBeadsStrip extends StatelessWidget {
  const _DecadeBeadsStrip({required this.beads, required this.color, required this.pendingColor});

  final DecadeBeads beads;
  final Color color;
  final Color pendingColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: beads.current != null
          ? 'Ave-Maria ${beads.current! + 1} de 10'
          : '${beads.done} de 10 Ave-Marias rezadas',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 10; i++)
              _Bead(
                color: i < beads.done || i == beads.current ? color : pendingColor,
                highlighted: i == beads.current,
              ),
          ],
        ),
      ),
    );
  }
}

class _Bead extends StatelessWidget {
  const _Bead({required this.color, required this.highlighted});

  final Color color;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: highlighted ? 30 : 22,
      height: highlighted ? 30 : 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: highlighted ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 3) : null,
        boxShadow: highlighted ? [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 10)] : null,
      ),
    );
  }
}
