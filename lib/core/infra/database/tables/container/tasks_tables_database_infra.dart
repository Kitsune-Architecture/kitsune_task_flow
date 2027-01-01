import 'package:drift/drift.dart';

/// `Tasks` table (Drift). It keeps `projectId` as a reference by identifier to
/// the project (nothing is embedded; the isolation between domains is at the
/// level of the data).
class Tasks extends Table {
  /// Auto-incremental identifier.
  IntColumn get id => integer().autoIncrement()();

  /// Project it belongs to (reference by id).
  IntColumn get projectId => integer()();

  /// Title of the task.
  TextColumn get title => text().withLength(min: 1, max: 200)();

  /// Whether it is completed.
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Creation date.
  DateTimeColumn get createdAt => dateTime()();
}
