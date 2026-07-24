import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'project_detail_logic.g.dart';

/// Estado de presentación del detalle de un proyecto.
sealed class ProjectDetailLogicState {
  const ProjectDetailLogicState();
}

/// Cargando.
class ProjectDetailLogicLoading extends ProjectDetailLogicState {
  const ProjectDetailLogicLoading();
}

/// Cargado.
class ProjectDetailLogicLoaded extends ProjectDetailLogicState {
  const ProjectDetailLogicLoaded({required this.project});

  /// Proyecto.
  final ProjectsDataRule project;
}

/// Fallo (por ejemplo, `not_found_` si el proyecto no existe).
class ProjectDetailLogicFailure extends ProjectDetailLogicState {
  const ProjectDetailLogicFailure({required this.message});

  /// Mensaje del fallo.
  final String message;
}

/// Coordinación y estado del detalle. Logic propia de la página (co-locada).
/// Es un family: depende del `projectId` que recibe en `build`.
@riverpod
class ProjectDetailLogic extends _$ProjectDetailLogic {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  ProjectDetailLogicState build(int projectId) {
    unawaited(_load(projectId));
    return const ProjectDetailLogicLoading();
  }

  Future<void> _load(int projectId) async {
    final result = await _consumer.fetchById(projectId);
    state = result.resolve<ProjectDetailLogicState>(
      onSuccess: (data, _) => ProjectDetailLogicLoaded(project: data),
      onFailure: (failure) => ProjectDetailLogicFailure(message: failure.message),
    );
  }
}
