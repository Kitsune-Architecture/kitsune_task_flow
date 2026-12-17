import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/configs/configs.dart';
import 'package:kitsune_task_flow/interface/app/router/router_app.dart';

export 'router/router_app.dart';

/// Widget raíz de la aplicación (barrel compuesto `app/`).
///
/// Usa `MaterialApp.router` y delega la navegación en `app/router/`.
class AppInterface extends StatelessWidget {
  /// Crea el widget raíz.
  const AppInterface({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstantConfig.applicationName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      routerConfig: appRouter,
    );
  }
}
