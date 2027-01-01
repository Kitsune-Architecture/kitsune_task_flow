import 'package:drift/drift.dart';

/// Table of the backups: which project each one belongs to, and its file.
class Backups extends Table {
  /// Auto-incremental identifier.
  IntColumn get id => integer().autoIncrement()();

  /// Project backed up (reference by id).
  IntColumn get projectId => integer()();

  /// Name of the file.
  TextColumn get file => text()();
}
