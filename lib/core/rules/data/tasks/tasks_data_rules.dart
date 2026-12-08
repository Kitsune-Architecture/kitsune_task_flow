/// Barrel del Dominio `tasks/` de la Estructura `data/`.
///
/// El Dominio tiene más de un archivo real (el data rule y los códigos de sus
/// fallos), así que viven en `container/` y este barrel los re-exporta.
library;

export 'container/key_tasks_data_rule.dart';
export 'container/tasks_data_rule.dart';
