/// Barrel of the domain `tables/`.
///
/// There is more than one real table now, so they live in `container/` and this
/// (normal) barrel re-exports them. (Before, with a single table, the file was
/// its own composite barrel.)
library;

export 'container/backups_tables_database_infra.dart';
export 'container/projects_tables_database_infra.dart';
export 'container/tasks_tables_database_infra.dart';
