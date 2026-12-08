import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/interface.dart';
import 'package:kitsune_task_flow/interface/shared/injections/injections_shared.dart';

import 'doubles/services_double.dart';

// #region app
/// La app entera, con los dobles de los services en lugar de los reales: la
/// interfaz se prueba sin tocar la base de datos (§8.3).
Widget _app(ProjectsServiceDouble projects) => ProviderScope(
  overrides: [
    projectsInjectionProvider.overrideWithValue(
      ProjectsConsumerRule(service: projects),
    ),
    tasksInjectionProvider.overrideWithValue(
      TasksConsumerRule(service: TasksServiceDouble()),
    ),
  ],
  child: const App(),
);
// #endregion app

void main() {
  testWidgets('Muestra la lista de proyectos vacía', (tester) async {
    await tester.pumpWidget(_app(ProjectsServiceDouble()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Proyectos'), findsOneWidget);
    expect(find.text('No hay proyectos aún'), findsOneWidget);
  });

  testWidgets('Dice por qué no se puede crear un proyecto repetido', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ProjectsServiceDouble([
          ProjectsDataRule.fromParts(
            id: 1,
            name: 'Mudanza',
            createdAt: DateTime(2026),
          ),
        ]),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Nuevo proyecto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mudanza');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();

    // La frase la escribe la interfaz, a partir de la clave del fallo.
    expect(find.text('Ya hay un proyecto con ese nombre.'), findsOneWidget);
  });
}
