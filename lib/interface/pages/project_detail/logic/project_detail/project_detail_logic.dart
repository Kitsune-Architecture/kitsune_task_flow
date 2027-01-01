import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'project_detail_logic.g.dart';

/// State of the detail of a project.
sealed class StateProjectDetail {
  const StateProjectDetail();
}

/// Loading.
final class LoadingProjectDetail extends StateProjectDetail {
  /// Constructor.
  const LoadingProjectDetail();
}

/// Loaded.
final class LoadedProjectDetail extends StateProjectDetail {
  /// Constructor.
  const LoadedProjectDetail({required this.project});

  /// Project.
  final ProjectsDataRule project;
}

/// The project could not be loaded (for example, because it no longer exists).
final class FailureProjectDetail extends StateProjectDetail {
  /// Constructor.
  const FailureProjectDetail({required this.failure});

  /// Failure.
  final FailuresResponseRule failure;
}

/// The page's own logic: the project it shows. It is a *family*: it depends on
/// the `projectId` it receives in `build`.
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
