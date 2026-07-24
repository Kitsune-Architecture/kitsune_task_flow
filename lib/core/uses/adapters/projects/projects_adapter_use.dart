import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Único punto de transformación entre el dato crudo (origin) y el modelo de
/// dominio (data rule). Sin estado, sin acceso a `infra/`, sin decisiones de
/// negocio. Es el firewall que produce el data rule agnóstico.
class ProjectsAdapterUse {
  const ProjectsAdapterUse._();

  /// Lectura: transforma el origin en el data rule limpio.
  static ProjectsDataRule toDataRule(ProjectsOriginUse origin) =>
      ProjectsDataRule.fromParts(
        id: origin.id,
        name: origin.name,
        createdAt: origin.createdAt,
      );
}
