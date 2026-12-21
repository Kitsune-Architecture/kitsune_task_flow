import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tasks_logic_project_detail.g.dart';

/// Estado de las tareas de un proyecto.
sealed class StateTasksProjectDetail {
  const StateTasksProjectDetail();
}

/// Cargando.
final class LoadingTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const LoadingTasksProjectDetail();
}

/// Sin tareas.
final class EmptyTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const EmptyTasksProjectDetail();
}

/// Con tareas.
final class LoadedTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const LoadedTasksProjectDetail({required this.tasks});

  /// Tareas del proyecto.
  final List<TasksDataRule> tasks;
}

/// Las tareas no se pudieron cargar.
final class FailureTasksProjectDetail extends StateTasksProjectDetail {
  /// Constructor.
  const FailureTasksProjectDetail({required this.failure});

  /// Fallo.
  final FailuresResponseRule failure;
}

// #region logic
/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.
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

  /// Crea una tarea. Devuelve el fallo, o `null` si salió bien.
  Future<FailuresResponseRule?> create(String title) async =>
      _failureOf(await _consumer.create(projectId, title));

  /// Marca o desmarca una tarea. Devuelve el fallo, o `null`.
  Future<FailuresResponseRule?> toggle(TasksDataRule task) async =>
      _failureOf(await _consumer.setDone(task.id, done: !task.done));

  /// Termina todas las pendientes. Devuelve la respuesta entera: se pueden
  /// haber terminado sin que quede la copia, y el dato lo dice.
  Future<ResponseRule<FinishedTasksDataRule>> finish() =>
      ref.read(finishingTasksInjectionProvider).finish(projectId);

  /// Elimina una tarea. Devuelve el fallo, o `null`.
  Future<FailuresResponseRule?> delete(int id) async =>
      _failureOf(await _consumer.delete(id));

  FailuresResponseRule? _failureOf<T>(ResponseRule<T> result) =>
      result.resolve<FailuresResponseRule?>(
        onSuccess: (_, _) => null,
        onFailure: (failure) => failure,
      );
}

// #endregion logic
