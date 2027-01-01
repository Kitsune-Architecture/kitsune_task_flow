import 'package:flutter/material.dart';

/// An icon and a message, centred: the empty or failed state of a list.
///
/// **It is independent**: it receives everything through parameters, reads
/// nothing and does not import the core. What it shows is given by whoever uses
/// it, already written.
class MessageComponentShared extends StatelessWidget {
  /// Constructor.
  const MessageComponentShared({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });

  /// Icon.
  final IconData icon;

  /// Message, already written.
  final String message;

  /// An optional button under the message (for example, "Retry").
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
