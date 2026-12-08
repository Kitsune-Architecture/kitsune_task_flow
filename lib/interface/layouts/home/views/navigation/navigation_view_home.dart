import 'package:flutter/material.dart';

/// La navegación del layout `home`: un raíl en ancho y una barra en angosto.
///
/// No lee nada: el layout le dice qué pestaña está activa y qué hacer al
/// elegir otra.
class NavigationViewHome extends StatelessWidget {
  /// Constructor.
  const NavigationViewHome({
    required this.selected,
    required this.onSelect,
    required this.wide,
    super.key,
  });

  /// Índice de la pestaña activa.
  final int selected;

  /// Qué hacer al elegir una pestaña.
  final ValueChanged<int> onSelect;

  /// Si hay sitio para el raíl.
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
