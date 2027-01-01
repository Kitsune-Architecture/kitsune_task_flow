import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// "About" page of the `home` layout.
class AboutPageHome extends StatelessWidget {
  /// Constructor.
  const AboutPageHome({super.key});

  /// Route.
  static const String path = '/about';

  /// Name of the route.
  static const String name = 'about';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AssetsConstantConfig.logo, width: 120),
              const SizedBox(height: 24),
              Text(
                AppConstantConfig.applicationName,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text('Versión ${AppConstantConfig.applicationVersion}'),
              const SizedBox(height: 16),
              Text(
                'App de referencia construida con Kitsune Architecture.',
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
