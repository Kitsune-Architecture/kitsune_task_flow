import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/core/core.dart';

void main() {
  group('ProjectsPolicyRule', () {
    test('removes the spaces around the name', () {
      expect(ProjectsPolicyRule.normalizedName('  Casa  '), 'Casa');
    });

    test('an empty name is not valid, and it says so with its key', () {
      expect(ProjectsPolicyRule.nameProblem(''), KeyProjectsDataRule.nameEmpty);
    });

    test('a name longer than the maximum is not valid', () {
      final name = 'a' * (ProjectsPolicyRule.nameMaxLength + 1);
      expect(
        ProjectsPolicyRule.nameProblem(name),
        KeyProjectsDataRule.nameTooLong,
      );
    });

    test('an ordinary name is valid', () {
      expect(ProjectsPolicyRule.nameProblem('Casa'), isNull);
    });
  });
}
