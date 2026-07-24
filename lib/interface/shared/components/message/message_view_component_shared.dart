import 'package:flutter/material.dart';

/// Vista centrada de ícono + mensaje. Reutilizable en estados vacíos, de fallo
/// o de marcador de posición.
class MessageViewComponentShared extends StatelessWidget {
  /// Constructor.
  const MessageViewComponentShared({
    required this.icon,
    required this.message,
    super.key,
  });

  /// Ícono a mostrar.
  final IconData icon;

  /// Mensaje.
  final String message;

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
          ],
        ),
      ),
    );
  }
}
