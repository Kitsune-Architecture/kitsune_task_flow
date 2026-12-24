import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/layouts/home/pages/projects/logic/logic_projects_home.dart';
import 'package:kitsune_task_flow/interface/pages/pages_interface.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

// #region view
/// La lista de proyectos. **Lee la lógica** y pinta su estado; sus filas
/// reciben lo que enseñan.
class ProjectListViewProjectsHome extends ConsumerWidget {
  /// Constructor.
  const ProjectListViewProjectsHome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(
    projectsLogicHomeProvider,
  )) {
    LoadingProjectsHome() => const Center(child: CircularProgressIndicator()),
    EmptyProjectsHome() => const MessageComponentShared(
      icon: Icons.folder_open_outlined,
      message: 'No hay proyectos aún',
    ),
    FailureProjectsHome(:final failure) => _failureSubViewProjectList(
      ref,
      failure,
    ),
    LoadedProjectsHome(:final projects) => _listSubViewProjectList(
      ref,
      projects,
    ),
  };
}

/// El fallo de la carga, con su frase y la opción de reintentar.
Widget _failureSubViewProjectList(
  WidgetRef ref,
  FailuresResponseRule failure,
) => MessageComponentShared(
  icon: Icons.error_outline,
  message: FailuresHelperShared.sentence(failure),
  action: ButtonComponentShared(
    label: 'Reintentar',
    onPressed: () => ref.read(projectsLogicHomeProvider.notifier).fetchAll(),
    settings: const SettingsButtonShared(waits: true),
  ),
);

/// La lista: una fila por proyecto.
Widget _listSubViewProjectList(
  WidgetRef ref,
  List<ProjectsDataRule> projects,
) => ListView.builder(
  itemCount: projects.length,
  itemBuilder: (context, index) {
    final project = projects[index];
    return _RowPartViewList(
      name: project.name,
      created: project.createdAt.label,
      onOpen: () => context.pushNamed(
        ProjectDetailPage.name,
        pathParameters: {'projectId': '${project.id}'},
      ),
      onDelete: () async {
        final failure = await ref
            .read(projectsLogicHomeProvider.notifier)
            .delete(project.id);
        if (context.mounted) {
          context.showFailure(failure);
        }
      },
    );
  },
);

/// Una fila de la lista: se repite, así que es una parte. No lee la lógica:
/// recibe lo que enseña y avisa de lo que se pulsa.
class _RowPartViewList extends StatelessWidget {
  const _RowPartViewList({
    required this.name,
    required this.created,
    required this.onOpen,
    required this.onDelete,
  });

  final String name;
  final String created;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.folder_outlined),
    title: Text(name),
    subtitle: Text('Creado: $created'),
    onTap: onOpen,
    trailing: IconButton(
      icon: const Icon(Icons.delete_outline),
      tooltip: 'Eliminar',
      onPressed: onDelete,
    ),
  );
}

// #endregion view
