import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'ofensiva_view_model.dart';

const _months = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
];
const _weekdays = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

class OfensivaView extends ConsumerWidget {
  const OfensivaView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ofensivaViewModelProvider);
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Não foi possível carregar a ofensiva.\n$e')),
          data: (s) => _Body(state: s),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.state});

  final OfensivaState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final vm = ref.read(ofensivaViewModelProvider.notifier);
    final first = DateTime(state.year, state.month);
    final daysInMonth = DateTime(state.year, state.month + 1, 0).day;
    final offset = first.weekday % 7; // domingo = 0

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text('${state.current}', style: theme.textTheme.displayLarge),
          Text(state.current == 1 ? 'dia seguido' : 'dias seguidos', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Maior sequência: ${state.longest}', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.chevron_left), tooltip: 'Mês anterior', onPressed: vm.mesAnterior),
              Text('${_months[state.month - 1]} de ${state.year}', style: theme.textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Próximo mês',
                onPressed: state.isCurrentMonth ? null : vm.proximoMes,
              ),
            ],
          ),
          Row(
            children: [
              for (final w in _weekdays)
                Expanded(child: Center(child: Text(w, style: theme.textTheme.labelMedium))),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < offset; i++) const SizedBox.shrink(),
              for (var day = 1; day <= daysInMonth; day++)
                _DayCell(
                  day: day,
                  prayed: state.prayedInMonth.contains(day),
                  pendingToday: state.isCurrentMonth && day == state.today.day && state.todayPending,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.prayed, required this.pendingToday});

  final int day;
  final bool prayed;
  final bool pendingToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Dia $day${prayed ? ', rezado' : pendingToday ? ', hoje, ainda sem oração' : ''}',
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: CustomPaint(
          painter: pendingToday ? _DashedCircle(scheme.primary) : null,
          child: Container(
            alignment: Alignment.center,
            decoration: prayed ? BoxDecoration(shape: BoxShape.circle, color: scheme.primary) : null,
            child: Text('$day', style: TextStyle(color: prayed ? scheme.onPrimary : scheme.onSurface)),
          ),
        ),
      ),
    );
  }
}

class _DashedCircle extends CustomPainter {
  _DashedCircle(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rect = Offset.zero & size;
    const dashes = 16;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * 2 * 3.141592653589793 / dashes, 2 * 3.141592653589793 / dashes * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCircle old) => old.color != color;
}
