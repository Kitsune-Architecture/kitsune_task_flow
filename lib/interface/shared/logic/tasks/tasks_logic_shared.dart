import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'tasks_logic_shared.g.dart';

/// Estado de presentación de la lista de tareas de un proyecto.
sealed class TasksLogicSharedState {
  const TasksLogicSharedState();
}

/// Cargando.
class TasksLogicSharedLoading extends TasksLogicSharedState {
  const TasksLogicSharedLoading();
}

/// Sin tareas.
class TasksLogicSharedEmpty extends TasksLogicSharedState {
  const TasksLogicSharedEmpty();
}

/// Con tareas.
class TasksLogicSharedLoaded extends TasksLogicSharedState {
  const TasksLogicSharedLoaded({required this.tasks});

  /// Tareas del proyecto.
  final List<TasksDataRule> tasks;
}

/// Fallo.
class TasksLogicSharedFailure extends TasksLogicSharedState {
  const TasksLogicSharedFailure({required this.message});

  /// Mensaje del fallo.
  final String message;
}

/// Coordinación y estado de las tareas de un proyecto. Logic **global**
/// (shared/logic), family por `projectId`. Se suscribe a una **operación
/// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
/// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
/// el `watch` re-emite ante cualquier cambio en la BD.
@riverpod
class TasksLogicShared extends _$TasksLogicShared {
  late int _projectId;

  TasksConsumerRule get _consumer => ref.read(tasksInjectionProvider);

  @override
  TasksLogicSharedState build(int projectId) {
    _projectId = projectId;

    final subscription = _consumer.watchByProject(projectId).listen((result) {
      state = result.resolve<TasksLogicSharedState>(
        onSuccess: (data, _) => data.isEmpty
            ? const TasksLogicSharedEmpty()
            : TasksLogicSharedLoaded(tasks: data),
        onFailure: (failure) => TasksLogicSharedFailure(message: failure.message),
      );
    });

    // Ciclo de vida: cancelar la suscripción al descartar la logic.
    ref.onDispose(subscription.cancel);

    return const TasksLogicSharedLoading();
  }

  /// Crea una tarea. Devuelve el mensaje de fallo, o `null` si tuvo éxito.
  Future<String?> create(String title) async {
    final result = await _consumer.create(_projectId, title);
    return result.resolve<String?>(
      onSuccess: (_, _) => null,
      onFailure: (failure) => failure.message,
    );
  }

  /// Marca/desmarca una tarea. Devuelve el mensaje de fallo, o `null` si OK.
  Future<String?> toggle(TasksDataRule task) async {
    final result = await _consumer.setDone(task.id, done: !task.done);
    return result.resolve<String?>(
      onSuccess: (_, _) => null,
      onFailure: (failure) => failure.message,
    );
  }

  /// Elimina una tarea. Devuelve el mensaje de fallo, o `null` si OK.
  Future<String?> delete(int id) async {
    final result = await _consumer.delete(id);
    return result.resolve<String?>(
      onSuccess: (_, _) => null,
      onFailure: (failure) => failure.message,
    );
  }
}
