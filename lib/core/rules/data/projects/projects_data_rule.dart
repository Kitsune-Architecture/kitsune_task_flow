/// Modelo de dominio limpio de un proyecto (Data Rule).
///
/// Dominio `projects` de la Estructura `data/`. Único archivo real, así que es
/// el barrel compuesto del Dominio. Constructor privado, factory semántica y
/// `copyWith`. Sin lógica de negocio, sin acceso a `infra/`, sin frameworks.
class ProjectsDataRule {
  /// Identificador.
  final int id;

  /// Nombre del proyecto.
  final String name;

  /// Fecha de creación.
  final DateTime createdAt;

  const ProjectsDataRule._({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Construye un `ProjectsDataRule` a partir de sus partes ya transformadas.
  factory ProjectsDataRule.fromParts({
    required int id,
    required String name,
    required DateTime createdAt,
  }) => ProjectsDataRule._(id: id, name: name, createdAt: createdAt);

  /// Copia con cambios.
  ProjectsDataRule copyWith({int? id, String? name, DateTime? createdAt}) =>
      ProjectsDataRule._(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
}
