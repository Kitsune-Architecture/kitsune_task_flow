import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/interface.dart';
import 'package:kitsune_task_flow/interface/shared/shared_interface.dart';

/// Doble del service de proyectos: no toca `infra/`. Se inyecta en el lugar
/// donde el injection pondría la implementación real.
class _FakeProjectsService implements ProjectsServiceRule {
  @override
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() async =>
      const SuccessResponseRule(data: <ProjectsDataRule>[]);

  @override
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id) async =>
      SuccessResponseRule(
        data: ProjectsDataRule.fromParts(
          id: id,
          name: 'Proyecto de prueba',
          createdAt: DateTime(2026),
        ),
      );

  @override
  Future<ResponseRule<ProjectsDataRule>> create(String name) async =>
      SuccessResponseRule(
        data: ProjectsDataRule.fromParts(
          id: 1,
          name: name,
          createdAt: DateTime(2026),
        ),
      );

  @override
  Future<ResponseRule<Unit>> delete(int id) async =>
      const SuccessResponseRule(data: unit);
}

void main() {
  testWidgets('Muestra la lista de proyectos (vacía) sin tocar la BD', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          projectsInjectionProvider.overrideWithValue(
            ProjectsConsumerRule(service: _FakeProjectsService()),
          ),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Proyectos'), findsOneWidget);
    expect(find.text('No hay proyectos aún'), findsOneWidget);
  });
}
