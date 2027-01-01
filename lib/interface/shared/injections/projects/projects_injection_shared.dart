import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Injection of the domain of projects (composition root).
///
/// The only place of `interface/` where the concrete implementation of the
/// service is decided: it creates the `ProjectsConsumerRule` with its
/// `ProjectsServiceUse` (R14). The day the local service is swapped for an
/// online one, this file changes and no screen notices.
final projectsInjectionProvider = Provider<ProjectsConsumerRule>((ref) {
  return ProjectsConsumerRule(service: ProjectsServiceUse());
});

/// Opening a project, first removing the backups that are left over.
final openingProjectsInjectionProvider = Provider<OpeningProjectsConsumerRule>((
  ref,
) {
  return OpeningProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});

/// Deleting a project, with its backup.
final removalProjectsInjectionProvider = Provider<RemovalProjectsConsumerRule>((
  ref,
) {
  return RemovalProjectsConsumerRule(
    projects: ProjectsServiceUse(),
    backups: BackupsServiceUse(),
  );
});
