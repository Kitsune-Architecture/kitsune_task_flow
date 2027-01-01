import 'package:flutter/material.dart';

/// The header of the detail: the name of the project and when it was created.
class HeaderViewProjectDetail extends StatelessWidget {
  /// Constructor.
  const HeaderViewProjectDetail({
    required this.name,
    required this.created,
    super.key,
  });

  /// Name of the project.
  final String name;

  /// Creation date, already written.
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
