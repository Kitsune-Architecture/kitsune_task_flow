import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Inyección del dominio de proyectos (composition root).
///
/// Único lugar de `interface/` donde se decide la implementación concreta del
/// service: instancia el `ProjectsConsumerRule` con su `ProjectsServiceUse`.
/// Provider de lectura. Único archivo real del Dominio: es su barrel compuesto.
final projectsInjectionProvider = Provider<ProjectsConsumerRule>((ref) {
  return ProjectsConsumerRule(service: ProjectsServiceUse());
});
