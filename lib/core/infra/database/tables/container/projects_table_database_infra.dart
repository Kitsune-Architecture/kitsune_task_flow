import 'package:drift/drift.dart';

/// Tabla `Projects` (Drift). Dominio `tables/` de la Estructura `database/`.
/// Única tabla por ahora, así que su archivo es el barrel compuesto del Dominio.
class Projects extends Table {
  /// Identificador autoincremental.
  IntColumn get id => integer().autoIncrement()();

  /// Nombre del proyecto.
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Fecha de creación.
  DateTimeColumn get createdAt => dateTime()();
}
