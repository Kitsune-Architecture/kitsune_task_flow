import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Implementación concreta de `ProjectsServiceRule`. Orquesta infra, origin y
/// adapter, y es la frontera de error: captura excepciones y las traduce a
/// fallos tipados. Nunca deja escapar una excepción hacia `interface/`.
class ProjectsServiceUse implements ProjectsServiceRule {
  final AppDatabaseInfra _db = AppDatabaseInfra.instance;

  @override
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() async {
    try {
      final rows = await _db.allProjects();
      final data = rows
          .map((r) => ProjectsAdapterUse.toDataRule(ProjectsOriginUse.fromRow(r)))
          .toList();
      return SuccessResponseRule(data: data);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id) async {
    try {
      final row = await _db.projectById(id);
      if (row == null) {
        return const FailureResponseRule(
          failure: NotFoundFailuresResponseRule('Proyecto no encontrado'),
        );
      }
      final data = ProjectsAdapterUse.toDataRule(ProjectsOriginUse.fromRow(row));
      return SuccessResponseRule(data: data);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<ProjectsDataRule>> create(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const FailureResponseRule(
        failure: ValidationFailuresResponseRule('El nombre no puede estar vacío'),
      );
    }
    try {
      if (await _db.existsByName(trimmed)) {
        return const FailureResponseRule(
          failure: ConflictFailuresResponseRule(
            'Ya existe un proyecto con ese nombre',
          ),
        );
      }
      final row = await _db.insertProject(name: trimmed);
      final data = ProjectsAdapterUse.toDataRule(ProjectsOriginUse.fromRow(row));
      return SuccessResponseRule(data: data);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<Unit>> delete(int id) async {
    try {
      final affected = await _db.deleteProjectCascade(id);
      if (affected == 0) {
        return const FailureResponseRule(
          failure: NotFoundFailuresResponseRule('Proyecto no encontrado'),
        );
      }
      return const SuccessResponseRule(data: unit);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }
}
