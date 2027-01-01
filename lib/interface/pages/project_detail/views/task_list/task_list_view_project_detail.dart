import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/logic/logic_project_detail.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

// #region view
/// The tasks of the project. **It reads the logic of the tasks** and paints its
/// state.
class TaskListViewProjectDetail extends ConsumerWidget {
  /// Constructor.
  const TaskListViewProjectDetail({required this.projectId, super.key});

  /// Id of the project.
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

  /// The list: one row per task. It is a method because it uses the [projectId]
  /// of its view.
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

/// A task of the list: it repeats, so it is a part. It receives what it shows
/// and reports what is pressed.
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
