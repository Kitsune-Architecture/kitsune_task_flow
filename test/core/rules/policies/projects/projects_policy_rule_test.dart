import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/core/core.dart';

void main() {
  group('ProjectsPolicyRule', () {
    test('quita los espacios alrededor del nombre', () {
      expect(ProjectsPolicyRule.normalizedName('  Casa  '), 'Casa');
    });

    test('un nombre vacío no vale, y lo dice con su clave', () {
      expect(ProjectsPolicyRule.nameProblem(''), KeyProjectsDataRule.nameEmpty);
    });

    test('un nombre más largo que el máximo no vale', () {
      final name = 'a' * (ProjectsPolicyRule.nameMaxLength + 1);
      expect(
        ProjectsPolicyRule.nameProblem(name),
        KeyProjectsDataRule.nameTooLong,
      );
    });

    test('un nombre normal vale', () {
      expect(ProjectsPolicyRule.nameProblem('Casa'), isNull);
    });
  });
}
