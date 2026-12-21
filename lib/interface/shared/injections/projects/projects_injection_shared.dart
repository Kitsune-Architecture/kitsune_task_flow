import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Inyección del dominio de proyectos (composition root).
///
/// Único lugar de `interface/` donde se decide la implementación concreta del
/// service: crea el `ProjectsConsumerRule` con su `ProjectsServiceUse` (R14).
/// El día que el service local se cambie por uno en línea, cambia este archivo
/// y ninguna pantalla se entera.
final projectsInjectionProvider = Provider<ProjectsConsumerRule>((ref) {
  return ProjectsConsumerRule(service: ProjectsServiceUse());
});

/// Abrir un proyecto, quitando antes las copias que sobran.
final openingProjectsInjectionProvider = Provider<OpeningProjectsConsumerRule>((
  ref,
) {
  return OpeningProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});

/// Borrar un proyecto, con su copia.
final removalProjectsInjectionProvider = Provider<RemovalProjectsConsumerRule>((
  ref,
) {
  return RemovalProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});
