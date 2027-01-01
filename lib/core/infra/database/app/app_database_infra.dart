import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:kitsune_task_flow/core/infra/database/tables/tables_database_infra.dart';

part 'app_database_infra.g.dart';

/// The Drift database. It inherits every operation of the resource from the
/// package, and that is why it is private: it does not leave `infra/` (§5.2.4).
@DriftDatabase(tables: [Projects, Tasks, Backups])
class _AppDrift extends _$_AppDrift {
  _AppDrift() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2 introduced the tasks table.
      if (from < 2) {
        await m.createTable(tasks);
      }
      // v3 introduced the backups table.
      if (from < 3) {
        await m.createTable(backups);
      }
    },
  );
}

/// Access to the local database (Drift). The only element of `core/` that opens
/// the database; it exposes raw queries that the service uses consume, and no
/// operation that is not written here. Composite barrel (main element + its
/// invisible `.g.dart`).
class AppDatabaseInfra {
  AppDatabaseInfra._();

  /// Single instance.
  static final AppDatabaseInfra instance = AppDatabaseInfra._();

  final _AppDrift _drift = _AppDrift();

  /// Closes the connection.
  Future<void> close() => _drift.close();

  // --- Projects ---

  /// Every project, from newest to oldest.
  Future<List<Project>> allProjects() => (_drift.select(
    _drift.projects,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  /// Returns the project with that id, or `null` if it does not exist.
  Future<Project?> projectById(int id) => (_drift.select(
    _drift.projects,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Tells whether a project with that name already exists.
  Future<bool> existsByName(String name) async {
    final rows = await (_drift.select(
      _drift.projects,
    )..where((t) => t.name.equals(name))).get();
    return rows.isNotEmpty;
  }

  /// Inserts a project and returns the raw row inserted.
  Future<Project> insertProject({required String name}) async {
    final id = await _drift
        .into(_drift.projects)
        .insert(
          ProjectsCompanion.insert(name: name, createdAt: DateTime.now()),
        );
    return (_drift.select(
      _drift.projects,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  // #region cascade
  /// Deletes a project and its tasks atomically (a transaction). Returns the
  /// number of projects deleted (0 or 1).
  Future<int> deleteProjectCascade(int id) => _drift.transaction(() async {
    await (_drift.delete(
      _drift.tasks,
    )..where((t) => t.projectId.equals(id))).go();
    return (_drift.delete(_drift.projects)..where((t) => t.id.equals(id))).go();
  });
  // #endregion cascade

  // --- Tasks ---

  /// Tasks of a project, from oldest to newest.
  Future<List<Task>> tasksByProject(int projectId) =>
      (_drift.select(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  /// Same as [tasksByProject] but reactive: it emits again when the table
  /// changes.
  Stream<List<Task>> watchTasksByProject(int projectId) =>
      (_drift.select(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  /// Inserts a task and returns the raw row inserted.
  Future<Task> insertTask({
    required int projectId,
    required String title,
  }) async {
    final id = await _drift
        .into(_drift.tasks)
        .insert(
          TasksCompanion.insert(
            projectId: projectId,
            title: title,
            createdAt: DateTime.now(),
          ),
        );
    return (_drift.select(
      _drift.tasks,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  /// Marks or unmarks a task as completed. Returns the rows affected.
  Future<int> setTaskDone(int id, {required bool done}) => (_drift.update(
    _drift.tasks,
  )..where((t) => t.id.equals(id))).write(TasksCompanion(done: Value(done)));

  /// Finishes the pending tasks of a project. Returns how many there were.
  Future<int> finishTasks(int projectId) =>
      (_drift.update(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId) & t.done.not()))
          .write(const TasksCompanion(done: Value(true)));

  /// Deletes a task by id. Returns the rows affected.
  Future<int> deleteTask(int id) =>
      (_drift.delete(_drift.tasks)..where((t) => t.id.equals(id))).go();

  // --- Backups ---

  /// Backups, from oldest to newest.
  Future<List<Backup>> allBackups() => (_drift.select(
    _drift.backups,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  /// Records a backup and returns its row.
  Future<Backup> insertBackup({
    required int projectId,
    required String file,
  }) async {
    final id = await _drift
        .into(_drift.backups)
        .insert(BackupsCompanion.insert(projectId: projectId, file: file));
    return (_drift.select(
      _drift.backups,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  /// Removes the record of a backup.
  Future<int> deleteBackup(int id) =>
      (_drift.delete(_drift.backups)..where((t) => t.id.equals(id))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'kitsune_task_flow.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
