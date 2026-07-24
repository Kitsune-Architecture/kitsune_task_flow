import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/pages_home.dart';

export 'pages/pages_home.dart';

/// Layout `home`: shell de navegación. Recibe la página activa (`child`) desde el
/// `ShellRoute` de go_router y la muestra junto a la navegación (rail en ancho,
/// barra inferior en angosto). La pestaña activa se **deriva de la ruta actual**;
/// no hay estado manual.
class HomeLayout extends StatelessWidget {
  /// Constructor.
  const HomeLayout({required this.child, super.key});

  /// Página activa (la provee el `ShellRoute`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = location.startsWith(AboutPage.path) ? 1 : 0;
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    void go(int i) => context.go(i == 1 ? AboutPage.path : ProjectsPage.path);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: go,
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder),
                  label: Text('Proyectos'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.info_outline),
                  selectedIcon: Icon(Icons.info),
                  label: Text('Acerca de'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: go,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Proyectos',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'Acerca de',
          ),
        ],
      ),
    );
  }
}
