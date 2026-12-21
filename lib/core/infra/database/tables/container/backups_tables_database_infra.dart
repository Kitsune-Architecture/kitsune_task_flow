import 'package:drift/drift.dart';

/// Tabla de las copias de seguridad: de qué proyecto es cada una y su archivo.
class Backups extends Table {
  /// Identificador autoincremental.
  IntColumn get id => integer().autoIncrement()();

  /// Proyecto copiado (referencia por id).
  IntColumn get projectId => integer()();

  /// Nombre del archivo.
  TextColumn get file => text()();
}
