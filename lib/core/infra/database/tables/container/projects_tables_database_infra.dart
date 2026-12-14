import 'package:drift/drift.dart';

/// Tabla `Projects` (Drift). Vive en el `container/` del Dominio `tables/`, junto a
/// la de las tareas: por eso su archivo lleva el nombre del Dominio.
class Projects extends Table {
  /// Identificador autoincremental.
  IntColumn get id => integer().autoIncrement()();

  /// Nombre del proyecto.
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Fecha de creación.
  DateTimeColumn get createdAt => dateTime()();
}
