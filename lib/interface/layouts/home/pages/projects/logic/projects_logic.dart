import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'projects_logic.g.dart';

/// Estado de presentación de la lista de proyectos (sellado para resolución
/// exhaustiva en la página).
sealed class ProjectsLogicState {
  const ProjectsLogicState();
}

/// Estado inicial.
class ProjectsLogicInitial extends ProjectsLogicState {
  const ProjectsLogicInitial();
}

/// Cargando.
class ProjectsLogicLoading extends ProjectsLogicState {
  const ProjectsLogicLoading();
}

/// Sin proyectos.
class ProjectsLogicEmpty extends ProjectsLogicState {
  const ProjectsLogicEmpty();
}

/// Con proyectos.
class ProjectsLogicLoaded extends ProjectsLogicState {
  const ProjectsLogicLoaded({required this.projects});

  /// Proyectos cargados.
  final List<ProjectsDataRule> projects;
}

/// Fallo al cargar la lista.
class ProjectsLogicFailure extends ProjectsLogicState {
  const ProjectsLogicFailure({required this.message});

  /// Mensaje del fallo.
  final String message;
}

/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` a través de su injection y traduce el
/// `ResponseRule<T>` a estados de interfaz con `.resolve()`. No decide negocio:
/// eso vive en `core/`.
@riverpod
class ProjectsLogic extends _$ProjectsLogic {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  ProjectsLogicState build() {
    unawaited(fetchAll());
    return const ProjectsLogicInitial();
  }

  /// Carga todos los proyectos.
  Future<void> fetchAll() async {
    state = const ProjectsLogicLoading();
    final result = await _consumer.fetchAll();
    state = result.resolve<ProjectsLogicState>(
      onSuccess: (data, _) => data.isEmpty
          ? const ProjectsLogicEmpty()
          : ProjectsLogicLoaded(projects: data),
      onFailure: (failure) => ProjectsLogicFailure(message: failure.message),
    );
  }

  /// Crea un proyecto. Devuelve el mensaje de fallo, o `null` si tuvo éxito.
  Future<String?> create(String name) async {
    final result = await _consumer.create(name);
    return result.resolve<Future<String?>>(
      onSuccess: (_, _) async {
        await fetchAll();
        return null;
      },
      onFailure: (failure) async => failure.message,
    );
  }

  /// Elimina un proyecto. Devuelve el mensaje de fallo, o `null` si tuvo éxito.
  Future<String?> delete(int id) async {
    final result = await _consumer.delete(id);
    return result.resolve<Future<String?>>(
      onSuccess: (_, _) async {
        await fetchAll();
        return null;
      },
      onFailure: (failure) async => failure.message,
    );
  }
}
