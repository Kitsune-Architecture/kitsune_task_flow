import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'projects_logic_home.g.dart';

/// State of the list of projects. Sealed: the view resolves it whole.
sealed class StateProjectsHome {
  const StateProjectsHome();
}

/// Loading.
final class LoadingProjectsHome extends StateProjectsHome {
  /// Constructor.
  const LoadingProjectsHome();
}

/// No projects.
final class EmptyProjectsHome extends StateProjectsHome {
  /// Constructor.
  const EmptyProjectsHome();
}

/// With projects.
final class LoadedProjectsHome extends StateProjectsHome {
  /// Constructor.
  const LoadedProjectsHome({required this.projects});

  /// Projects.
  final List<ProjectsDataRule> projects;
}

/// The list could not be loaded. It carries **the failure, not a sentence**:
/// the sentence is written by whoever paints, with the helper of the failures.
final class FailureProjectsHome extends StateProjectsHome {
  /// Constructor.
  const FailureProjectsHome({required this.failure});

  /// Failure.
  final FailuresResponseRule failure;
}

// #region logic
/// Coordination and state of the list of projects.
///
/// It consumes the `ProjectsConsumerRule` through its injection and translates
/// the universal response into states with `.resolve()`. It decides no
/// business: that lives in `core/`.
@riverpod
class ProjectsLogicHome extends _$ProjectsLogicHome {
  ProjectsConsumerRule get _consumer => ref.read(projectsInjectionProvider);

  @override
  StateProjectsHome build() {
    unawaited(fetchAll());
    return const LoadingProjectsHome();
  }

  /// Loads every project.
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

  /// Creates a project. Returns the failure, or `null` if it went well.
  Future<FailuresResponseRule?> create(String name) async =>
      _refreshing(await _consumer.create(name));

  /// Deletes a project and its tasks, with its backup made. Returns the
  /// failure, or `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _refreshing(await ref.read(removalProjectsInjectionProvider).delete(id));

  /// If it went well, loads the list again.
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
