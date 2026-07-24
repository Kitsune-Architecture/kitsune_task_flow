import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/configs/configs.dart';
import 'package:kitsune_task_flow/interface/pages/project_detail/project_detail_page.dart'
    show ProjectDetailPage;
import 'package:kitsune_task_flow/interface/layouts/home/pages/projects/logic/projects_logic.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

/// Pantalla de proyectos. Observa el estado de su `logic` y dispara acciones.
/// Al tocar un proyecto navega a su detalle.
class ProjectsPage extends ConsumerWidget {
  /// Constructor.
  const ProjectsPage({super.key});

  /// Ruta de esta página (pestaña del layout).
  static const String path = '/projects';

  /// Nombre de la ruta.
  static const String name = 'projects';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(projectsLogicProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proyectos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Acerca de',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: AppConstantConfig.applicationName,
              applicationVersion: AppConstantConfig.applicationVersion,
              applicationIcon: Image.asset(AssetsConstantConfig.logo, width: 64),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: switch (state) {
        ProjectsLogicInitial() => const SizedBox.shrink(),
        ProjectsLogicLoading() => const Center(child: CircularProgressIndicator()),
        ProjectsLogicEmpty() => const MessageViewComponentShared(
          icon: Icons.folder_open_outlined,
          message: 'No hay proyectos aún',
        ),
        ProjectsLogicFailure(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.read(projectsLogicProvider.notifier).fetchAll(),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        ProjectsLogicLoaded(:final projects) => ListView.builder(
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index];
            return ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(project.name),
              subtitle: Text('Creado: ${project.createdAt.label}'),
              onTap: () => context.pushNamed(
                ProjectDetailPage.name,
                pathParameters: {'projectId': project.id.toString()},
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final error = await ref
                      .read(projectsLogicProvider.notifier)
                      .delete(project.id);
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
      },
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    var name = '';
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo proyecto'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nombre'),
          onChanged: (value) => name = value,
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(name),
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final error = await ref.read(projectsLogicProvider.notifier).create(result);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }
}
