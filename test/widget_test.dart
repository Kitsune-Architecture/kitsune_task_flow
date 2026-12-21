import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

import 'doubles/services_double.dart';

// #region app
/// La app entera, con los dobles de los services en lugar de los reales: la
/// interfaz se prueba sin tocar la base de datos (§8.3).
Widget _app(
  ProjectsServiceDouble projects, {
  List<TasksDataRule> withTasks = const [],
  bool backupsFail = false,
}) {
  final tasks = TasksServiceDouble(withTasks);
  final backups = BackupsServiceDouble(fails: backupsFail);
  return ProviderScope(
    overrides: [
      projectsInjectionProvider.overrideWithValue(
        ProjectsConsumerRule(service: projects),
      ),
      openingProjectsInjectionProvider.overrideWithValue(
        OpeningProjectsConsumerRule(projects: projects, backups: backups),
      ),
      removalProjectsInjectionProvider.overrideWithValue(
        RemovalProjectsConsumerRule(projects: projects, backups: backups),
      ),
      tasksInjectionProvider.overrideWithValue(
        TasksConsumerRule(service: tasks),
      ),
      finishingTasksInjectionProvider.overrideWithValue(
        FinishingTasksConsumerRule(tasks: tasks, backups: backups),
      ),
    ],
    child: const AppInterface(),
  );
}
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

  testWidgets('Termina las tareas aunque la copia falle, y lo dice', (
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
        withTasks: [
          TasksDataRule.fromParts(
            id: 1,
            projectId: 1,
            title: 'Pintar',
            done: false,
            createdAt: DateTime(2026),
          ),
        ],
        backupsFail: true,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mudanza'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Terminar todas las tareas'));
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    expect(
      find.text(
        'Las tareas están terminadas, pero no se pudo guardar la copia.',
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('Abre un proyecto y lo borra', (tester) async {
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
    await tester.tap(find.text('Mudanza'));
    await tester.pumpAndSettle();
    expect(find.text('Mudanza'), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('No hay proyectos aún'), findsOneWidget);
  });
}
