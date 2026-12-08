import 'package:flutter/material.dart';

/// La cabecera del detalle: el nombre del proyecto y cuándo se creó.
class HeaderViewProjectDetail extends StatelessWidget {
  /// Constructor.
  const HeaderViewProjectDetail({
    required this.name,
    required this.created,
    super.key,
  });

  /// Nombre del proyecto.
  final String name;

  /// Fecha de creación, ya escrita.
  final String created;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text('Creado: $created'),
        ],
      ),
    );
  }
}
