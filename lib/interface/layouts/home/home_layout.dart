import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/pages_home.dart';
import 'package:kitsune_task_flow/interface/layouts/home/views/views_home.dart';

export 'pages/pages_home.dart';

// #region layout
/// `home` layout: the frame its pages share, the navigation.
///
/// It is a `ShellRoute` (`app/router/home/`): it receives the active page
/// ([child]) and places it next to its navigation, a rail when wide and a bar
/// when narrow. **The active tab is derived from the route**: there is no
/// manual state.
class HomeLayout extends StatelessWidget {
  /// Constructor.
  const HomeLayout({required this.child, super.key});

  /// Active page (given by the `ShellRoute`).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final selected = location.startsWith(AboutPageHome.path) ? 1 : 0;
    final wide = MediaQuery.sizeOf(context).width >= 720;

    // Between screens, by name: never `Navigator` to change route.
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
