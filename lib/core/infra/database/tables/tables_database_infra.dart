/// Barrel del Dominio `tables/`.
///
/// Ahora hay más de una tabla real, así que viven en `container/` y este barrel
/// (normal) las re-exporta. (Antes, con una sola tabla, el archivo era su propio
/// barrel compuesto.)
library;

export 'container/backups_tables_database_infra.dart';
export 'container/projects_tables_database_infra.dart';
export 'container/tasks_tables_database_infra.dart';
