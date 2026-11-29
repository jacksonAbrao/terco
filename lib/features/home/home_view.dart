import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/mystery.dart';
import '../terco/terco_view_model.dart';
import 'home_view_model.dart';

const _weekdayNames = ['Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];
const _monthNames = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];

String _label(MysteryType m) => switch (m) {
      MysteryType.gozosos => 'Gozosos',
      MysteryType.dolorosos => 'Dolorosos',
      MysteryType.gloriosos => 'Gloriosos',
      MysteryType.luminosos => 'Luminosos',
    };

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeViewModelProvider);
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Não foi possível carregar a tela inicial.\n$e')),
          data: (s) => _Body(state: s),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final decadeColors = theme.extension<DecadeColors>()!.colors;
    final flame = decadeColors[2];
    final d = state.today;
    final dateLabel = '${_weekdayNames[d.weekday - 1]}, ${d.day} de ${_monthNames[d.month - 1]}';
    final titles = state.mystery.titles;
    final next = state.decadesDone < 5
        ? '${state.decadesDone + 1}ª dezena · ${titles[state.decadesDone]}'
        : 'Terço de hoje concluído';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dateLabel, style: theme.textTheme.bodyMedium),
                  Text('Paz e bem', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Semantics(
              label: 'Ofensiva de ${state.current} dias',
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(999)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_fire_department, color: flame, size: 24),
                    const SizedBox(width: 4),
                    Text('${state.current}',
                        style: theme.textTheme.titleMedium?.copyWith(color: flame, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _Card(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.local_fire_department, color: flame, size: 76),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${state.current}',
                          style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, height: 1)),
                      Text(state.current == 1 ? 'dia seguido' : 'dias seguidos',
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text('Maior sequência: ${state.longest} ${state.longest == 1 ? 'dia' : 'dias'}',
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final day in state.week) _DayDot(day: day, color: flame)],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (state.todayPending)
          _Banner(
            icon: Icons.schedule,
            color: flame,
            text: state.current > 0
                ? 'Sua ofensiva de ${state.current} ${state.current == 1 ? 'dia termina' : 'dias termina'} hoje à meia-noite. Reze ao menos uma dezena.'
                : 'Reze uma dezena hoje para começar sua ofensiva.',
          )
        else
          Builder(builder: (context) => _Banner(
                icon: Icons.check,
                color: decadeColors[1],
                text: 'Ofensiva de hoje garantida. Que tal terminar o terço?',
              )),
        const SizedBox(height: 18),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('Mistérios ${_label(state.mystery)}',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text('${state.decadesDone} de 5 dezenas', style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < 5; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Opacity(
                        opacity: i < state.decadesDone ? 1 : i == state.decadesDone ? 0.55 : 0.22,
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(color: decadeColors[i], borderRadius: BorderRadius.circular(999)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(next, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 14),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () async {
                    await ref.read(tercoViewModelProvider.notifier).iniciar();
                    if (context.mounted) context.go('/leitura');
                  },
                  child: Text(state.hasSession || state.decadesDone > 0 ? 'Continuar o terço' : 'Começar o terço'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(24),
        ),
        child: child,
      );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
          ],
        ),
      );
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.day, required this.color});

  final WeekDay day;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (String semantics, Widget dot) = switch (day.status) {
      DayStatus.done => (
          'rezou',
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: Icon(Icons.check, size: 20, color: scheme.surface),
          ),
        ),
      DayStatus.pendingToday => (
          'hoje, ainda sem oração',
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2.5)),
          ),
        ),
      DayStatus.missed => (
          'não rezou',
          Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.surfaceContainerHighest)),
        ),
      DayStatus.future => (
          'dia futuro',
          Container(width: 34, height: 34, decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.surfaceContainerHighest.withValues(alpha: 0.5))),
        ),
    };
    return Semantics(
      label: '${day.label}, $semantics',
      excludeSemantics: true,
      child: SizedBox(
        width: 40,
        child: Column(children: [
          Text(day.label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 6),
          dot,
        ]),
      ),
    );
  }
}
