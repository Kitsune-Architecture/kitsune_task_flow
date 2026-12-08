import 'package:flutter/material.dart';

/// Un ícono y un mensaje, centrados: el estado vacío o fallido de una lista.
///
/// **Es independiente**: recibe todo por parámetros, no lee nada y no importa el
/// núcleo. Lo que enseña se lo da quien lo usa, ya escrito.
class MessageComponentShared extends StatelessWidget {
  /// Constructor.
  const MessageComponentShared({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });

  /// Ícono.
  final IconData icon;

  /// Mensaje, ya escrito.
  final String message;

  /// Un botón opcional debajo del mensaje (por ejemplo, «Reintentar»).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            if (action case final action?) ...[
              const SizedBox(height: 12),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
