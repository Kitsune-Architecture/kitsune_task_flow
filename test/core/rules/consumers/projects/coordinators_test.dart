import 'dart:io';

import 'package:drift/drift.dart'
    show
        DatabaseSchemaEntity,
        GeneratedDatabase,
        MigrationStrategy,
        Table,
        TableInfo,
        driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// The real services, with the real database and the real disk. **The failures
/// are true ones**: a SQLite trigger that aborts the write, or a folder that
/// cannot be created. No doubles.
class _Folder extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Folder(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

/// **Another connection to the same file**, to look at the tables and cause the
/// failures: `AppDatabaseInfra` only gives its operations, and none is for the
/// tests.
class _Side extends GeneratedDatabase {
  _Side(super.executor);
  @override
  int get schemaVersion => 3;
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];
  @override
  Iterable<DatabaseSchemaEntity> get allSchemaEntities => const [];
  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});
}

FailuresResponseRule? failureOf(ResponseRule<Object?> response) =>
    response.resolve(onSuccess: (_, _) => null, onFailure: (f) => f);
T dataOf<T>(ResponseRule<T> response) => response.resolve(
  onSuccess: (data, _) => data,
  onFailure: (f) => throw StateError('$f'),
);
final isDown = isA<InfrastructureFailuresResponseRule>();

void main() {
  late Directory folder;
  late final _Side database;
  final projects = ProjectsServiceUse();
  final tasks = TasksServiceUse();
  final backups = BackupsServiceUse();
  final removal = RemovalProjectsConsumerRule(
    projects: projects,
    backups: backups,
  );
  final opening = OpeningProjectsConsumerRule(
    projects: projects,
    backups: backups,
  );
  final finishing = FinishingTasksConsumerRule(tasks: tasks, backups: backups);

  Directory backupsFolder() => Directory('${folder.path}/backups');
  int files() =>
      backupsFolder().existsSync() ? backupsFolder().listSync().length : 0;
  Future<int> rows(String table) async =>
      (await database
              .customSelect('SELECT COUNT(*) AS n FROM $table')
              .getSingle())
          .read<int>('n');

  /// Makes [operation] on [table] truly fail.
  Future<void> breakIt(String operation, String table) =>
      database.customStatement(
        'CREATE TRIGGER broken_${operation}_$table BEFORE $operation ON $table '
        "BEGIN SELECT RAISE(ABORT, 'provocado'); END",
      );
  Future<void> repair() async {
    final broken = await database
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'")
        .get();
    for (final row in broken) {
      await database.customStatement(
        'DROP TRIGGER ${row.read<String>('name')}',
      );
    }
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = Directory.systemTemp.createTempSync('coordinadores');
    PathProviderPlatform.instance = _Folder(folder.path);
    // The first query creates the file and its tables.
    await AppDatabaseInfra.instance.allProjects();
    database = _Side(
      NativeDatabase(File('${folder.path}/kitsune_task_flow.sqlite')),
    );
  });
  setUp(() async {
    await repair();
    for (final table in ['tasks', 'projects', 'backups']) {
      await database.customStatement('DELETE FROM $table');
    }
    final place = backupsFolder();
    if (place.existsSync()) place.deleteSync(recursive: true);
    final wall = File(place.path);
    if (wall.existsSync()) wall.deleteSync();
  });
  tearDownAll(() async {
    await database.close();
    await AppDatabaseInfra.instance.close();
    folder.deleteSync(recursive: true);
  });

  Future<int> projectWithTasks() async {
    final id = dataOf(await projects.create('Casa')).id;
    dataOf(await tasks.create(id, 'Pintar'));
    dataOf(await tasks.create(id, 'Barrer'));
    return id;
  }

  group('1 · the failure stops it, with a proof (deleting with a backup)', () {
    test('all well: it is backed up and deleted', () async {
      final id = await projectWithTasks();
      expect(failureOf(await removal.delete(id)), isNull);
      expect((await rows('projects'), await rows('tasks')), (0, 0));
      expect((await rows('backups'), files()), (1, 1));
    });
    test(
      'the backup fails: its failure comes out and nothing is deleted',
      () async {
        final id = await projectWithTasks();
        File(backupsFolder().path).writeAsStringSync('not a folder');
        expect(failureOf(await removal.delete(id)), isDown);
        expect((await rows('projects'), await rows('tasks')), (1, 2));
      },
    );
    test(
      'the deletion fails: its failure comes out and the backup stays',
      () async {
        final id = await projectWithTasks();
        await breakIt('DELETE', 'projects');
        expect(failureOf(await removal.delete(id)), isDown);
        expect((await rows('backups'), files()), (1, 1));
      },
    );
    test(
      'the failure that comes out is the one of the service that failed',
      () async {
        expect(
          failureOf(await removal.delete(999)),
          isA<NotFoundFailuresResponseRule>(),
        );
      },
    );
    test('if the project is not there, it leaves no useless backup', () async {
      await removal.delete(999);
      expect((await rows('backups'), files()), (0, 0));
    });
    test('a backup of another project is not valid', () async {
      final id = await projectWithTasks();
      final other = dataOf(await backups.guard(id + 1));
      expect(
        failureOf(await projects.delete(id, other)),
        isA<ConflictFailuresResponseRule>(),
      );
      expect(await rows('projects'), 1);
    });
  });

  group('2 · atomic: what was already done is undone', () {
    test(
      'the tasks are deleted first, the project fails, and they come back',
      () async {
        final id = await projectWithTasks();
        await breakIt('DELETE', 'projects');
        await removal.delete(id);
        expect((await rows('projects'), await rows('tasks')), (1, 2));
      },
    );
    test('two resources: if the row fails, the file is deleted', () async {
      final id = await projectWithTasks();
      dataOf(await backups.guard(id));
      await breakIt('INSERT', 'backups');
      expect(failureOf(await backups.guard(id)), isDown);
      expect((await rows('backups'), files()), (1, 1));
    });
  });

  group(
    '3 · it does not stop, and is not told (opening while removing old backups)',
    () {
      test('the cleanup fails and it opens all the same', () async {
        final id = await projectWithTasks();
        for (var i = 0; i < 5; i++) {
          dataOf(await backups.guard(id));
        }
        await breakIt('DELETE', 'backups');
        expect(failureOf(await backups.prune()), isDown);
        expect(dataOf(await opening.open(id)).name, 'Casa');
      });
      test(
        'both fail: the one of the main operation comes out, not the first',
        () async {
          final id = await projectWithTasks();
          for (var i = 0; i < 5; i++) {
            dataOf(await backups.guard(id));
          }
          await breakIt('DELETE', 'backups');
          expect(
            failureOf(await opening.open(999)),
            isA<NotFoundFailuresResponseRule>(),
          );
        },
      );
    },
  );

  group(
    '4 · it does not stop, and is told (finishing the tasks with their backup)',
    () {
      Future<int> pending() async =>
          (await database
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM tasks WHERE done = 0',
                  )
                  .getSingle())
              .read<int>('n');

      test('todo bien', () async {
        final id = await projectWithTasks();
        final finished = dataOf(await finishing.finish(id));
        expect((finished.count, finished.hasBackup), (2, true));
        expect((await pending(), files()), (0, 1));
      });
      test('the backup fails: it is a success that says so', () async {
        final id = await projectWithTasks();
        await breakIt('INSERT', 'backups');
        final finished = dataOf(await finishing.finish(id));
        expect((finished.count, finished.hasBackup), (2, false));
        expect((await pending(), files()), (0, 0));
      });
      test(
        'the tasks fail: their failure comes out and nothing is backed up',
        () async {
          final id = await projectWithTasks();
          await breakIt('UPDATE', 'tasks');
          expect(failureOf(await finishing.finish(id)), isDown);
          expect((await pending(), files()), (2, 0));
        },
      );
      test('only the ones of its project', () async {
        await projectWithTasks();
        final other = dataOf(await projects.create('Taller')).id;
        expect(dataOf(await finishing.finish(other)).count, 0);
        expect(await pending(), 2);
      });
    },
  );
}
