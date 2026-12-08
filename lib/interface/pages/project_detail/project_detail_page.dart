import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/logic/logic_project_detail.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/views/views_project_detail.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

// #region page
/// Detalle de un proyecto: página independiente, a pantalla completa.
///
/// Junta dos dominios, cada uno con su lógica: el proyecto
/// (`ProjectDetailLogic`) y sus tareas (`TasksLogicProjectDetail`). La página
/// es la única entrada a sus vistas.
class ProjectDetailPage extends ConsumerWidget {
  /// Constructor.
  const ProjectDetailPage({required this.projectId, super.key});

  /// Id del proyecto.
  final int projectId;

  /// Plantilla de ruta (con el parámetro del id).
  static const String path = '/project/:projectId';

  /// Nombre de la ruta.
  static const String name = 'project_detail';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del proyecto')),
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

  /// Pide el título y crea la tarea.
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
