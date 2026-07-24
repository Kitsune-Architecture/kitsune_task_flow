import 'package:drift/drift.dart';

/// Tabla `Tasks` (Drift). Guarda `projectId` como referencia por identificador
/// al proyecto (no hay embebido; el aislamiento entre dominios es a nivel de dato).
class Tasks extends Table {
  /// Identificador autoincremental.
  IntColumn get id => integer().autoIncrement()();

  /// Proyecto al que pertenece (referencia por id).
  IntColumn get projectId => integer()();

  /// Título de la tarea.
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// Si está completada.
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Fecha de creación.
  DateTimeColumn get createdAt => dateTime()();
}
