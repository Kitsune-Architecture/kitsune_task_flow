import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/failures/failures_helper_shared.dart';

void main() {
  group('FailuresHelperShared', () {
    test('a failure without a key says the general sentence of its type', () {
      expect(
        FailuresHelperShared.sentence(const NotFoundFailuresResponseRule()),
        'Lo que se busca ya no está.',
      );
    });

    test('a failure with a key says the sentence of its code', () {
      expect(
        FailuresHelperShared.sentence(
          const ConflictFailuresResponseRule.keyed(
            KeyProjectsDataRule.nameTaken,
          ),
        ),
        'Ya hay un proyecto con ese nombre.',
      );
    });

    test('a refined type writes its sentence with its data', () {
      expect(
        FailuresHelperShared.sentence(
          const TooLongValidationFailuresResponseRule(
            KeyTasksDataRule.titleTooLong,
            limit: 200,
          ),
        ),
        'Un título no pasa de 200 caracteres.',
      );
    });

    test('never reads the technical message', () {
      expect(
        FailuresHelperShared.sentence(
          const InfrastructureFailuresResponseRule('SqliteException(5)'),
        ),
        isNot(contains('Sqlite')),
      );
    });
  });
}
