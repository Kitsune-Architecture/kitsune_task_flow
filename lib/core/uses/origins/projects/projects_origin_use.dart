import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// Dato crudo de un proyecto tal como regresa de `infra/` (fila Drift `Project`),
/// sin transformar. El origin puede conocer el formato de su fuente; el
/// agnosticismo se garantiza desde el adapter hacia arriba.
class ProjectsOriginUse {
  /// Identificador.
  final int id;

  /// Nombre.
  final String name;

  /// Fecha de creación (tal como la entrega la fuente).
  final DateTime createdAt;

  /// Constructor.
  const ProjectsOriginUse({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Arma el origin a partir de la fila cruda de la base de datos.
  factory ProjectsOriginUse.fromRow(Project row) => ProjectsOriginUse(
    id: row.id,
    name: row.name,
    createdAt: row.createdAt,
  );
}
