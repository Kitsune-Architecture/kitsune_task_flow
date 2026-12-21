import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'projects_logic_home.g.dart';

/// Estado de la lista de proyectos. Sellado: la vista lo resuelve entero.
sealed class StateProjectsHome {
  const StateProjectsHome();
}

/// Cargando.
final class LoadingProjectsHome extends StateProjectsHome {
  /// Constructor.
  const LoadingProjectsHome();
}

/// Sin proyectos.
final class EmptyProjectsHome extends StateProjectsHome {
  /// Constructor.
  const EmptyProjectsHome();
}

/// Con proyectos.
final class LoadedProjectsHome extends StateProjectsHome {
  /// Constructor.
  const LoadedProjectsHome({required this.projects});

  /// Proyectos.
  final List<ProjectsDataRule> projects;
}

/// La lista no se pudo cargar. Lleva **el fallo, no una frase**: la frase la
/// escribe quien pinta, con el ayudante de los fallos.
final class FailureProjectsHome extends StateProjectsHome {
  /// Constructor.
  const FailureProjectsHome({required this.failure});

  /// Fallo.
  final FailuresResponseRule failure;
}

// #region logic
/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
/// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.
@riverpod
class ProjectsLogicHome extends _$ProjectsLogicHome {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  StateProjectsHome build() {
    unawaited(fetchAll());
    return const LoadingProjectsHome();
  }

  /// Carga todos los proyectos.
  Future<void> fetchAll() async {
    final result = await _consumer.fetchAll();
    if (!ref.mounted) {
      return;
    }
    state = result.resolve<StateProjectsHome>(
      onSuccess: (data, _) => data.isEmpty
          ? const EmptyProjectsHome()
          : LoadedProjectsHome(projects: data),
      onFailure: (failure) => FailureProjectsHome(failure: failure),
    );
  }

  /// Crea un proyecto. Devuelve el fallo, o `null` si salió bien.
  Future<FailuresResponseRule?> create(String name) async =>
      _refreshing(await _consumer.create(name));

  /// Elimina un proyecto y sus tareas, con su copia hecha. Devuelve el fallo, o
  /// `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _refreshing(await ref.read(removalProjectsInjectionProvider).delete(id));

  /// Si salió bien, vuelve a cargar la lista.
  Future<FailuresResponseRule?> _refreshing<T>(ResponseRule<T> result) =>
      result.resolve<Future<FailuresResponseRule?>>(
        onSuccess: (_, _) async {
          await fetchAll();
          return null;
        },
        onFailure: (failure) async => failure,
      );
}

// #endregion logic
