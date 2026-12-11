import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/core/core.dart';
import 'package:kitsune_task_flow/interface/shared/helpers/failures/failures_helper_shared.dart';

void main() {
  group('FailuresHelperShared', () {
    test('un fallo sin clave dice la frase general de su tipo', () {
      expect(
        FailuresHelperShared.sentence(const NotFoundFailuresResponseRule()),
        'Lo que se busca ya no está.',
      );
    });

    test('un fallo con clave dice la frase de su código', () {
      expect(
        FailuresHelperShared.sentence(
          const ConflictFailuresResponseRule.keyed(
            KeyProjectsDataRule.nameTaken,
          ),
        ),
        'Ya hay un proyecto con ese nombre.',
      );
    });

    test('un tipo refinado escribe su frase con sus datos', () {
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

    test('nunca lee el mensaje técnico', () {
      expect(
        FailuresHelperShared.sentence(
          const InfrastructureFailuresResponseRule('SqliteException(5)'),
        ),
        isNot(contains('Sqlite')),
      );
    });
  });
}
