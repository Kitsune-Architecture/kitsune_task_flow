import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/logic/logic_project_detail.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

// #region view
/// Las tareas del proyecto. **Lee la lógica de las tareas** y pinta su estado.
class TaskListViewProjectDetail extends ConsumerWidget {
  /// Constructor.
  const TaskListViewProjectDetail({required this.projectId, super.key});

  /// Id del proyecto.
  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Text('Tareas', style: Theme.of(context).textTheme.titleMedium),
      ),
      Expanded(
        child: switch (ref.watch(tasksLogicProjectDetailProvider(projectId))) {
          LoadingTasksProjectDetail() => const Center(
            child: CircularProgressIndicator(),
          ),
          EmptyTasksProjectDetail() => const MessageComponentShared(
            icon: Icons.check_circle_outline,
            message: 'No hay tareas aún',
          ),
          FailureTasksProjectDetail(:final failure) => MessageComponentShared(
            icon: Icons.error_outline,
            message: FailuresHelperShared.sentence(failure),
          ),
          LoadedTasksProjectDetail(:final tasks) => _listSubViewTaskList(
            ref,
            tasks,
          ),
        },
      ),
    ],
  );

  /// La lista: una fila por tarea. Es un método porque usa el [projectId] de
  /// su vista.
  Widget _listSubViewTaskList(WidgetRef ref, List<TasksDataRule> tasks) {
    final logic = ref.read(tasksLogicProjectDetailProvider(projectId).notifier);
    return ListView.builder(
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];

        Future<void> notify(Future<FailuresResponseRule?> action) async {
          final failure = await action;
          if (context.mounted) {
            context.showFailure(failure);
          }
        }

        return _RowPartViewList(
          title: task.title,
          done: task.done,
          onToggle: () => notify(logic.toggle(task)),
          onDelete: () => notify(logic.delete(task.id)),
        );
      },
    );
  }
}

/// Una tarea de la lista: se repite, así que es una parte. Recibe lo que
/// enseña y avisa de lo que se pulsa.
class _RowPartViewList extends StatelessWidget {
  const _RowPartViewList({
    required this.title,
    required this.done,
    required this.onToggle,
    required this.onDelete,
  });

  final String title;
  final bool done;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: done,
    controlAffinity: ListTileControlAffinity.leading,
    onChanged: (_) => onToggle(),
    title: Text(
      title,
      style: done
          ? const TextStyle(decoration: TextDecoration.lineThrough)
          : null,
    ),
    secondary: IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Eliminar',
      onPressed: onDelete,
    ),
  );
}

// #endregion view
