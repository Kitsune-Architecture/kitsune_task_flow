// The screenshots of Kitsune's Flutter tutorial.
//
// They are generated with a command, so that they do not go stale:
//
//   flutter test screenshots
//
// They mount the app with the doubles of the services (no database), with the
// real Material fonts, and save each screen in `screenshots/images/`, next to a
// `manifest.json` that says which version of the example they come from. They
// are not in `test/` so that `flutter test` does not redo them on every run.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/configs/configs.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

import '../test/doubles/services_double.dart';

const String _out = 'screenshots/images';
const Size _wide = Size(1280, 800);
const Size _narrow = Size(390, 844);
const double _ratio = 2;

final GlobalKey _shot = GlobalKey();
final List<Map<String, Object>> _taken = [];

void main() {
  setUpAll(_loadFonts);

  tearDownAll(() {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    String field(String pattern) =>
        RegExp(pattern, multiLine: true).firstMatch(pubspec)!.group(1)!;

    // The version of the Base the example follows is in its kitsune.json.
    final kitsune =
        jsonDecode(File('kitsune.json').readAsStringSync())
            as Map<String, Object?>;

    File('$_out/manifest.json').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'example': field(r'^version:\s*([\d.]+)'), 'spec': kitsune['base']! as String, 'images': _taken})}\n',
    );
  });

  testWidgets('projects_wide', (tester) async {
    await _open(tester, _wide);
    await _take(tester, 'projects_wide', 'The list of projects, when wide');
  });

  testWidgets('projects_narrow', (tester) async {
    await _open(tester, _narrow);
    await _take(tester, 'projects_narrow', 'The list of projects, when narrow');
  });

  testWidgets('projects_empty', (tester) async {
    await _open(tester, _narrow, projects: const []);
    await _take(tester, 'projects_empty', 'No projects: a component');
  });

  testWidgets('new_project', (tester) async {
    await _open(tester, _wide);
    await tester.tap(find.byTooltip('Nuevo proyecto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mudanza');
    await tester.pumpAndSettle();
    await _take(
      tester,
      'new_project',
      'The dialog of shared/ that asks for the name',
    );
  });

  testWidgets('name_taken', (tester) async {
    await _open(tester, _wide);
    await tester.tap(find.byTooltip('Nuevo proyecto'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mudanza');
    await tester.tap(find.text('Crear'));
    await tester.pumpAndSettle();
    await _take(
      tester,
      'name_taken',
      'The failure with a key, told by the interface',
    );
  });

  testWidgets('project_detail', (tester) async {
    await _open(tester, _wide);
    await tester.tap(find.text('Lanzamiento de la app'));
    await tester.pumpAndSettle();
    await _take(tester, 'project_detail', 'The detail: two views, two logics');
  });

  testWidgets('about', (tester) async {
    await _open(tester, _wide);
    await tester.tap(find.text('Acerca de').first);
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => precacheImage(
        const AssetImage(AssetsConstantConfig.logo),
        tester.element(find.byType(Scaffold).last),
      ),
    );
    await tester.pumpAndSettle();
    await _take(tester, 'about', 'The "About" page');
  });
}

/// Mounts the app on a screen of logical [size], with the doubles.
Future<void> _open(
  WidgetTester tester,
  Size size, {
  List<ProjectsDataRule>? projects,
}) async {
  tester.view
    ..physicalSize = size * _ratio
    ..devicePixelRatio = _ratio;
  addTearDown(tester.view.reset);

  // In tests, Flutter paints shadows as a solid outline; in a screenshot they
  // are wanted as in the app.
  debugDisableShadows = false;

  // The router is global: each screenshot starts at the list.
  appRouter.go(ProjectsPageHome.path);

  final service = ProjectsServiceDouble(projects ?? _projects);
  final tasks = TasksServiceDouble(_tasks);
  final backups = BackupsServiceDouble();

  await tester.pumpWidget(
    RepaintBoundary(
      key: _shot,
      child: ProviderScope(
        overrides: [
          projectsInjectionProvider.overrideWithValue(
            ProjectsConsumerRule(service: service),
          ),
          openingProjectsInjectionProvider.overrideWithValue(
            OpeningProjectsConsumerRule(projects: service, backups: backups),
          ),
          removalProjectsInjectionProvider.overrideWithValue(
            RemovalProjectsConsumerRule(projects: service, backups: backups),
          ),
          tasksInjectionProvider.overrideWithValue(
            TasksConsumerRule(service: tasks),
          ),
          finishingTasksInjectionProvider.overrideWithValue(
            FinishingTasksConsumerRule(tasks: tasks, backups: backups),
          ),
        ],
        child: const AppInterface(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Saves what is seen as `<name>.png` and records it in the manifest.
Future<void> _take(WidgetTester tester, String name, String caption) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: _ratio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_out/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  _taken.add({'file': '$name.png', 'caption': caption});
  // Flutter requires the test to leave it as it was.
  debugDisableShadows = true;
}

/// The real Material fonts, from the Flutter SDK itself: without them, the test
/// paints each letter as a block.
Future<void> _loadFonts() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(
        Platform.resolvedExecutable,
      ).parent.parent.parent.parent.parent.parent.path;
  final fonts = '$root/bin/cache/artifacts/material_fonts';

  Future<ByteData> read(String file) async =>
      ByteData.sublistView(File('$fonts/$file').readAsBytesSync());

  await (FontLoader('Roboto')
        ..addFont(read('roboto-regular.ttf'))
        ..addFont(read('roboto-medium.ttf'))
        ..addFont(read('roboto-bold.ttf')))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('materialicons-regular.otf'))).load();
}

final List<ProjectsDataRule> _projects = [
  ProjectsDataRule.fromParts(
    id: 1,
    name: 'Lanzamiento de la app',
    createdAt: DateTime(2026, 12, 7, 9, 30),
  ),
  ProjectsDataRule.fromParts(
    id: 2,
    name: 'Mudanza',
    createdAt: DateTime(2026, 12, 3, 18, 5),
  ),
  ProjectsDataRule.fromParts(
    id: 3,
    name: 'Curso de Flutter',
    createdAt: DateTime(2026, 11, 28, 11),
  ),
];

final List<TasksDataRule> _tasks = [
  TasksDataRule.fromParts(
    id: 1,
    projectId: 1,
    title: 'Diseñar la pantalla de inicio',
    done: true,
    createdAt: DateTime(2026, 12, 7, 9, 40),
  ),
  TasksDataRule.fromParts(
    id: 2,
    projectId: 1,
    title: 'Escribir las pruebas de arquitectura',
    done: false,
    createdAt: DateTime(2026, 12, 7, 9, 45),
  ),
  TasksDataRule.fromParts(
    id: 3,
    projectId: 1,
    title: 'Publicar la versión 2.1',
    done: false,
    createdAt: DateTime(2026, 12, 7, 9, 50),
  ),
];
