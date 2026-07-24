import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/logic/project_detail_logic.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

/// Pantalla de detalle de un proyecto. Coordina dos dominios: el proyecto
/// (`projectDetailLogicProvider`, logic propia) y sus tareas
/// (`tasksLogicSharedProvider`, logic global).
class ProjectDetailPage extends ConsumerWidget {
  /// Constructor.
  const ProjectDetailPage({required this.projectId, super.key});

  /// Id del proyecto.
  final int projectId;

  /// Plantilla de ruta (incluye el parámetro del id).
  static const String path = '/project/:projectId';

  /// Nombre de la ruta.
  static const String name = 'project_detail';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectState = ref.watch(projectDetailLogicProvider(projectId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del proyecto')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateTaskDialog(context, ref),
        child: const Icon(Icons.add_task),
      ),
      body: switch (projectState) {
        ProjectDetailLogicLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        ProjectDetailLogicFailure(:final message) => Center(
          child: Text(message, textAlign: TextAlign.center),
        ),
        ProjectDetailLogicLoaded(:final project) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text('Creado: ${project.createdAt.label}'),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
              child: Text('Tareas', style: Theme.of(context).textTheme.titleMedium),
            ),
            Expanded(child: _TasksSection(projectId: projectId)),
          ],
        ),
      },
    );
  }

  Future<void> _showCreateTaskDialog(BuildContext context, WidgetRef ref) async {
    var title = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva tarea'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Título'),
          onChanged: (value) => title = value,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(title),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final error = await ref
        .read(tasksLogicSharedProvider(projectId).notifier)
        .create(result);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }
}

/// Sección de tareas del proyecto (observa la logic global de tareas).
class _TasksSection extends ConsumerWidget {
  const _TasksSection({required this.projectId});

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasksLogicSharedProvider(projectId));
    return switch (state) {
      TasksLogicSharedLoading() => const Center(child: CircularProgressIndicator()),
      TasksLogicSharedEmpty() => const MessageViewComponentShared(
        icon: Icons.check_circle_outline,
        message: 'No hay tareas aún',
      ),
      TasksLogicSharedFailure(:final message) => Center(
        child: Text(message, textAlign: TextAlign.center),
      ),
      TasksLogicSharedLoaded(:final tasks) => ListView.builder(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return CheckboxListTile(
            value: task.done,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (_) async {
              final error = await ref
                  .read(tasksLogicSharedProvider(projectId).notifier)
                  .toggle(task);
              if (error != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
              }
            },
            title: Text(
              task.title,
              style: task.done
                  ? const TextStyle(decoration: TextDecoration.lineThrough)
                  : null,
            ),
            secondary: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final error = await ref
                    .read(tasksLogicSharedProvider(projectId).notifier)
                    .delete(task.id);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error)),
                  );
                }
              },
            ),
          );
        },
      ),
    };
  }
}
