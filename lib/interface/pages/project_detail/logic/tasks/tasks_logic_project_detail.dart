import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tasks_logic_project_detail.g.dart';

/// State of the tasks of a project.
sealed class StateTasksProjectDetail {
  const StateTasksProjectDetail();
}

/// Loading.
final class LoadingTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const LoadingTasksProjectDetail();
}

/// No tasks.
final class EmptyTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const EmptyTasksProjectDetail();
}

/// With tasks.
final class LoadedTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const LoadedTasksProjectDetail({required this.tasks});

  /// Tasks of the project.
  final List<TasksDataRule> tasks;
}

/// The tasks could not be loaded.
final class FailureTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const FailureTasksProjectDetail({required this.failure});

  /// Failure.
  final FailuresResponseRule failure;
}

// #region logic
/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.
@riverpod
class TasksLogicProjectDetail extends _$TasksLogicProjectDetail {
  TasksConsumerRule get _consumer => ref.read(tasksInjectionProvider);

  @override
  StateTasksProjectDetail build(int projectId) {
    final subscription = _consumer.watchByProject(projectId).listen((result) {
      state = result.resolve<StateTasksProjectDetail>(
        onSuccess: (data, _) => data.isEmpty
            ? const EmptyTasksProjectDetail()
            : LoadedTasksProjectDetail(tasks: data),
        onFailure: (failure) => FailureTasksProjectDetail(failure: failure),
      );
    });
    ref.onDispose(subscription.cancel);
    return const LoadingTasksProjectDetail();
  }

  /// Creates a task. Returns the failure, or `null` if it went well.
  Future<FailuresResponseRule?> create(String title) async =>
      _failureOf(await _consumer.create(projectId, title));

  /// Marks or unmarks a task. Returns the failure, or `null`.
  Future<FailuresResponseRule?> toggle(TasksDataRule task) async =>
      _failureOf(await _consumer.setDone(task.id, done: !task.done));

  /// Finishes all the pending ones. Returns the whole response: they may have
  /// been finished without the backup being made, and the data says so.
  Future<ResponseRule<FinishedTasksDataRule>> finish() =>
      ref.read(finishingTasksInjectionProvider).finish(projectId);

  /// Deletes a task. Returns the failure, or `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _failureOf(await _consumer.delete(id));

  FailuresResponseRule? _failureOf<T>(ResponseRule<T> result) =>
      result.resolve<FailuresResponseRule?>(
        onSuccess: (_, _) => null,
        onFailure: (failure) => failure,
      );
}

// #endregion logic
