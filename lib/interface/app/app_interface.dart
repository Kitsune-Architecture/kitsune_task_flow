import 'package:flutter/material.dart';
import 'package:kitsune_task_flow/configs/configs.dart';
import 'package:kitsune_task_flow/interface/app/router/router_app.dart';

export 'router/router_app.dart';

/// Root widget of the application (composite barrel `app/`).
///
/// It uses `MaterialApp.router` and delegates navigation to `app/router/`.
class AppInterface extends StatelessWidget {
  /// Creates the root widget.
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
