import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'project_detail_logic.g.dart';

/// Estado del detalle de un proyecto.
sealed class StateProjectDetail {
  const StateProjectDetail();
}

/// Cargando.
final class LoadingProjectDetail extends StateProjectDetail {
  /// Constructor.
  const LoadingProjectDetail();
}

/// Cargado.
final class LoadedProjectDetail extends StateProjectDetail {
  /// Constructor.
  const LoadedProjectDetail({required this.project});

  /// Proyecto.
  final ProjectsDataRule project;
}

/// El proyecto no se pudo cargar (por ejemplo, porque ya no existe).
final class FailureProjectDetail extends StateProjectDetail {
  /// Constructor.
  const FailureProjectDetail({required this.failure});

  /// Fallo.
  final FailuresResponseRule failure;
}

/// La lógica propia de la página: el proyecto que enseña. Es un *family*:
/// depende del `projectId` que recibe en `build`.
@riverpod
class ProjectDetailLogic extends _$ProjectDetailLogic {
  OpeningProjectsConsumerRule get _consumer =>
      ref.read(openingProjectsInjectionProvider);

  @override
  StateProjectDetail build(int projectId) {
    unawaited(_load(projectId));
    return const LoadingProjectDetail();
  }

  Future<void> _load(int projectId) async {
    final result = await _consumer.open(projectId);
    if (!ref.mounted) {
      return;
    }
    state = result.resolve<StateProjectDetail>(
      onSuccess: (data, _) => LoadedProjectDetail(project: data),
      onFailure: (failure) => FailureProjectDetail(failure: failure),
    );
  }
}
