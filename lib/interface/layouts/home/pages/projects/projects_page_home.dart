import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/projects/logic/logic_projects_home.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/projects/views/views_projects_home.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

/// Projects page of the `home` layout: the list and the button to create.
class ProjectsPageHome extends ConsumerWidget {
  /// Constructor.
  const ProjectsPageHome({super.key});

  /// Route.
  static const String path = '/projects';

  /// Name of the route.
  static const String name = 'projects';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proyectos')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nuevo proyecto',
        onPressed: () => _create(context, ref),
        child: const Icon(Icons.add),
      ),
      body: const ProjectListViewProjectsHome(),
    );
  }

  // #region create
  /// Asks for the name and creates the project. **What failed is told by the
  /// helper of the failures**, from the type and the key `core/` gives.
  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final name = await TextDialogShared.open(
      context,
      title: 'Nuevo proyecto',
      label: 'Nombre',
      confirm: 'Crear',
    );
    if (name == null) {
      return;
    }
    final failure = await ref
        .read(projectsLogicHomeProvider.notifier)
        .create(name);
    if (context.mounted) {
      context.showFailure(failure);
    }
  }

  // #endregion create
}
