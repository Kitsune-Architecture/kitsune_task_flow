import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

import 'doubles/services_double.dart';

// #region app
/// The whole app, with the doubles of the services in place of the real ones:
/// the interface is tested without touching the database (§8.3).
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
  testWidgets('Shows the empty list of projects', (tester) async {
    await tester.pumpWidget(_app(ProjectsServiceDouble()));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Proyectos'), findsOneWidget);
    expect(find.text('No hay proyectos aún'), findsOneWidget);
  });

  testWidgets('Says why a repeated project cannot be created', (tester) async {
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

    // The sentence is written by the interface, from the key of the failure.
    expect(find.text('Ya hay un proyecto con ese nombre.'), findsOneWidget);
  });

  testWidgets('Finishes the tasks even if the backup fails, and says so', (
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

  testWidgets('Opens a project and deletes it', (tester) async {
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
