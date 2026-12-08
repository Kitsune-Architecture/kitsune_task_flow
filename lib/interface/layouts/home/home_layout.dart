import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/pages_home.dart';
import 'package:kitsune_task_flow/interface/layouts/home/views/views_home.dart';

export 'pages/pages_home.dart';

// #region layout
/// Layout `home`: el marco que comparten sus páginas, la navegación.
///
/// Es un `ShellRoute` (`app/router/home/`): recibe la página activa ([child])
/// y la pone junto a su navegación, un raíl en ancho y una barra en angosto.
/// **La pestaña activa se deriva de la ruta**: no hay estado manual.
class HomeLayout extends StatelessWidget {
  /// Constructor.
  const HomeLayout({required this.child, super.key});

  /// Página activa (la da el `ShellRoute`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selected = location.startsWith(AboutPageHome.path) ? 1 : 0;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    // Entre pantallas, por nombre: nunca `Navigator` para cambiar de ruta.
    void select(int index) => context.goNamed(
      index == 1 ? AboutPageHome.name : ProjectsPageHome.name,
    );

    final navigation = NavigationViewHome(
      selected: selected,
      onSelect: select,
      wide: wide,
    );

    return Scaffold(
      body: wide
          ? Row(
              children: [
                navigation,
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide ? null : navigation,
    );
  }
}

// #endregion layout
