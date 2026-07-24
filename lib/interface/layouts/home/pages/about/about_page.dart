import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// Página "Acerca de": información de la app. Segunda pestaña del layout.
class AboutPage extends StatelessWidget {
  /// Constructor.
  const AboutPage({super.key});

  /// Ruta.
  static const String path = '/about';

  /// Nombre de la ruta.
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
