import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/logic/logic_project_detail.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/views/views_project_detail.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

// #region page
/// Detail of a project: standalone page, full screen.
///
/// It brings together two domains, each with its logic: the project
/// (`ProjectDetailLogic`) and its tasks (`TasksLogicProjectDetail`). The page
/// is the only entry to its views.
class ProjectDetailPage extends ConsumerWidget {
  /// Constructor.
  const ProjectDetailPage({required this.projectId, super.key});

  /// Id of the project.
  final int projectId;

  /// Route template (with the parameter of the id).
  static const String path = '/project/:projectId';

  /// Name of the route.
  static const String name = 'project_detail';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del proyecto'),
        actions: [
          IconButton(
            tooltip: 'Terminar todas las tareas',
            onPressed: () => _finish(context, ref),
            icon: const Icon(Icons.done_all),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nueva tarea',
        onPressed: () => _create(context, ref),
        child: const Icon(Icons.add_task),
      ),
      body: switch (ref.watch(projectDetailLogicProvider(projectId))) {
        LoadingProjectDetail() => const Center(
          child: CircularProgressIndicator(),
        ),
        FailureProjectDetail(:final failure) => MessageComponentShared(
          icon: Icons.error_outline,
          message: FailuresHelperShared.sentence(failure),
        ),
        LoadedProjectDetail(:final project) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeaderViewProjectDetail(
              name: project.name,
              created: project.createdAt.label,
            ),
            const Divider(),
            Expanded(child: TaskListViewProjectDetail(projectId: projectId)),
          ],
        ),
      },
    );
  }

  /// Finishes every task. If only the backup failed, it says both things: what
  /// was done and what was not.
  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(tasksLogicProjectDetailProvider(projectId).notifier)
        .finish();
    if (!context.mounted) {
      return;
    }
    result.resolve(
      onSuccess: (finished, _) {
        if (!finished.hasBackup) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Las tareas están terminadas, pero no se pudo guardar la copia.',
              ),
            ),
          );
        }
      },
      onFailure: context.showFailure,
    );
  }

  /// Asks for the title and creates the task.
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final title = await TextDialogShared.open(
      context,
      title: 'Nueva tarea',
      label: 'Título',
      confirm: 'Crear',
    );
    if (title == null) {
      return;
    }
    final failure = await ref
        .read(tasksLogicProjectDetailProvider(projectId).notifier)
        .create(title);
    if (context.mounted) {
      context.showFailure(failure);
    }
  }
}

// #endregion page
