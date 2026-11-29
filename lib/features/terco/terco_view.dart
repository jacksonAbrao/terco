import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/mystery.dart';
import 'rosary_painter.dart';
import 'terco_view_model.dart';

String _label(MysteryType m) => switch (m) {
      MysteryType.gozosos => 'Gozosos',
      MysteryType.dolorosos => 'Dolorosos',
      MysteryType.gloriosos => 'Gloriosos',
      MysteryType.luminosos => 'Luminosos',
    };

class TercoView extends ConsumerWidget {
  const TercoView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tercoViewModelProvider);
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Não foi possível carregar o terço.\n$e')),
          data: (s) => _Body(state: s),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});

  final TercoState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final decadeColors = Theme.of(context).extension<DecadeColors>()!.colors;
    final vm = ref.read(tercoViewModelProvider.notifier);
    final title = state.decadesDone < 5 ? state.mystery.titles[state.decadesDone] : 'Terço concluído';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('Mistérios ${_label(state.mystery)}', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(title, style: textTheme.bodyMedium, textAlign: TextAlign.center),
          if (!state.hasSession) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final m in MysteryType.values)
                  ChoiceChip(
                    label: Text(_label(m)),
                    selected: m == state.mystery,
                    onSelected: (_) => vm.escolherMisterio(m),
                  ),
              ],
            ),
          ],
          Expanded(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: RosaryPainter(
                      decadesDone: state.decadesDone,
                      beadsInCurrent: state.beadsInCurrent,
                      decadeColors: decadeColors,
                      pendingColor: scheme.surfaceContainerHighest,
                      stemColor: scheme.outline,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Align(
                    alignment: const Alignment(0, -0.55),
                    child: Text(
                      '${state.decadesDone} de 5\nmistérios rezados',
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () async {
              await vm.iniciar();
              if (context.mounted) context.go('/leitura');
            },
            child: Text(state.hasSession ? 'Continuar' : 'Começar'),
          ),
        ],
      ),
    );
  }
}
