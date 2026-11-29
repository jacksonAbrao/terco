import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_view.dart';
import '../features/leitura/leitura_view.dart';
import '../features/ofensiva/ofensiva_view.dart';
import '../features/perfil/perfil_view.dart';
import '../features/terco/terco_view.dart';

final router = GoRouter(
  initialLocation: '/inicio',
  routes: [
    ShellRoute(
      builder: (context, state, child) => _Shell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/inicio', builder: (_, _) => const HomeView()),
        GoRoute(path: '/terco', builder: (_, _) => const TercoView()),
        GoRoute(path: '/ofensiva', builder: (_, _) => const OfensivaView()),
        GoRoute(path: '/perfil', builder: (_, _) => const PerfilView()),
      ],
    ),
    GoRoute(path: '/leitura', builder: (_, _) => const LeituraView()),
  ],
);

const _tabs = [
  ('/inicio', Icons.home_outlined, 'Início'),
  ('/terco', Icons.circle_outlined, 'Terço'),
  ('/ofensiva', Icons.local_fire_department_outlined, 'Ofensiva'),
  ('/perfil', Icons.person_outline, 'Perfil'),
];

class _Shell extends StatelessWidget {
  const _Shell({required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final index = _tabs.indexWhere((t) => location.startsWith(t.$1)).clamp(0, _tabs.length - 1);
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(_tabs[i].$1),
        destinations: [
          for (final t in _tabs) NavigationDestination(icon: Icon(t.$2), label: t.$3),
        ],
      ),
    );
  }
}
