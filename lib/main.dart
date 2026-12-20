import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

/// El archivo de arranque del proceso.
///
/// Fuera de las tres capas. Su única responsabilidad es arrancar la app:
/// envolver el árbol en un `ProviderScope` (necesario para Riverpod) y montar
/// el widget raíz `AppInterface` expuesto por `interface/`.
void main() => runApp(const ProviderScope(child: AppInterface()));
