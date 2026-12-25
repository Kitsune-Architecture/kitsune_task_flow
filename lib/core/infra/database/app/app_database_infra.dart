import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:kitsune_task_flow/core/infra/database/tables/tables_database_infra.dart';

part 'app_database_infra.g.dart';

/// La base de Drift. Hereda del paquete todas las operaciones del recurso, y por
/// eso es privada: no sale de `infra/` (§5.2.4).
@DriftDatabase(tables: [Projects, Tasks, Backups])
class _AppDrift extends _$_AppDrift {
  _AppDrift() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // v2 introdujo la tabla de tareas.
      if (from < 2) {
        await m.createTable(tasks);
      }
      // v3 introdujo la tabla de copias.
      if (from < 3) {
        await m.createTable(backups);
      }
    },
  );
}

/// Acceso a la base de datos local (Drift). Único elemento de `core/` que abre
/// la BD; expone consultas crudas que consumen los service uses, y ninguna
/// operación que no esté escrita aquí. Barrel compuesto (elemento principal +
/// su `.g.dart` invisible).
class AppDatabaseInfra {
  AppDatabaseInfra._();

  /// Instancia única.
  static final AppDatabaseInfra instance = AppDatabaseInfra._();

  final _AppDrift _drift = _AppDrift();

  /// Cierra la conexión.
  Future<void> close() => _drift.close();

  // --- Projects ---

  /// Todos los proyectos, del más nuevo al más viejo.
  Future<List<Project>> allProjects() => (_drift.select(
    _drift.projects,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  /// Devuelve el proyecto con ese id, o `null` si no existe.
  Future<Project?> projectById(int id) => (_drift.select(
    _drift.projects,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Indica si ya existe un proyecto con ese nombre.
  Future<bool> existsByName(String name) async {
    final rows = await (_drift.select(
      _drift.projects,
    )..where((t) => t.name.equals(name))).get();
    return rows.isNotEmpty;
  }

  /// Inserta un proyecto y devuelve la fila cruda insertada.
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
  /// Elimina un proyecto y sus tareas de forma atómica (transacción).
  /// Devuelve el número de proyectos eliminados (0 o 1).
  Future<int> deleteProjectCascade(int id) => _drift.transaction(() async {
    await (_drift.delete(
      _drift.tasks,
    )..where((t) => t.projectId.equals(id))).go();
    return (_drift.delete(_drift.projects)..where((t) => t.id.equals(id))).go();
  });
  // #endregion cascade

  // --- Tasks ---

  /// Tareas de un proyecto, de la más vieja a la más nueva.
  Future<List<Task>> tasksByProject(int projectId) =>
      (_drift.select(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

  /// Igual que [tasksByProject] pero reactivo: re-emite cuando cambia la tabla.
  Stream<List<Task>> watchTasksByProject(int projectId) =>
      (_drift.select(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  /// Inserta una tarea y devuelve la fila cruda insertada.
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

  /// Marca/desmarca una tarea como completada. Devuelve filas afectadas.
  Future<int> setTaskDone(int id, {required bool done}) => (_drift.update(
    _drift.tasks,
  )..where((t) => t.id.equals(id))).write(TasksCompanion(done: Value(done)));

  /// Termina las tareas pendientes de un proyecto. Devuelve cuántas eran.
  Future<int> finishTasks(int projectId) =>
      (_drift.update(_drift.tasks)
            ..where((t) => t.projectId.equals(projectId) & t.done.not()))
          .write(const TasksCompanion(done: Value(true)));

  /// Elimina una tarea por id. Devuelve filas afectadas.
  Future<int> deleteTask(int id) =>
      (_drift.delete(_drift.tasks)..where((t) => t.id.equals(id))).go();

  // --- Backups ---

  /// Copias, de la más vieja a la más nueva.
  Future<List<Backup>> allBackups() => (_drift.select(
    _drift.backups,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();

  /// Anota una copia y devuelve su fila.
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

  /// Quita la anotación de una copia.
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
