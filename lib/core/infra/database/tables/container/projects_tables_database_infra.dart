import 'package:drift/drift.dart';

/// `Projects` table (Drift). It lives in the `container/` of the domain
/// `tables/`, next to the one of the tasks: that is why its file carries the
/// name of the domain.
class Projects extends Table {
  /// Auto-incremental identifier.
  IntColumn get id => integer().autoIncrement()();

  /// Name of the project.
  TextColumn get name => text().withLength(min: 1, max: 120)();

  /// Creation date.
  DateTimeColumn get createdAt => dateTime()();
}
