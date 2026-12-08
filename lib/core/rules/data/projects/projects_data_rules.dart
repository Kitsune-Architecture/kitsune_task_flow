/// Barrel del Dominio `projects/` de la Estructura `data/`.
///
/// El Dominio tiene más de un archivo real (el data rule y los códigos de sus
/// fallos), así que viven en `container/` y este barrel los re-exporta.
library;

export 'container/key_projects_data_rule.dart';
export 'container/projects_data_rule.dart';
