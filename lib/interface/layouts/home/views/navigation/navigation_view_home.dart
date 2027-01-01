import 'package:flutter/material.dart';

/// The navigation of the `home` layout: a rail when wide and a bar when narrow.
///
/// It reads nothing: the layout tells it which tab is active and what to do
/// when another is chosen.
class NavigationViewHome extends StatelessWidget {
  /// Constructor.
  const NavigationViewHome({
    required this.selected,
    required this.onSelect,
    required this.wide,
    super.key,
  });

  /// Index of the active tab.
  final int selected;

  /// What to do when a tab is chosen.
  final ValueChanged<int> onSelect;

  /// Whether there is room for the rail.
  final bool wide;

  @override
  Widget build(BuildContext context) =>
      wide ? _railSubViewNavigation() : _barSubViewNavigation();

  Widget _railSubViewNavigation() => NavigationRail(
    selectedIndex: selected,
    onDestinationSelected: onSelect,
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
  );

  Widget _barSubViewNavigation() => NavigationBar(
    selectedIndex: selected,
    onDestinationSelected: onSelect,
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
  );
}
