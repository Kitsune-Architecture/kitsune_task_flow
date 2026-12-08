import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **La respuesta universal** (R19 y R21).
void main() {
  final files = ScanArchitecture.files();

  test('R19 · toda operación de un contrato devuelve ResponseRule', () {
    final found = <String>{};

    for (final file in files) {
      if (!file.path.startsWith('lib/core/rules/services/') &&
          !file.path.startsWith('lib/core/rules/consumers/')) {
        continue;
      }
      for (final match in RegExp(
        r'^ {2}(?=\S)([\w<>?,\s]+?)\s+(\w+)\(',
        multiLine: true,
      ).allMatches(file.code)) {
        final type = match.group(1)!.trim();
        final name = match.group(2)!;
        if (type.contains('ResponseRule') ||
            name.startsWith('_') ||
            file.declaredClasses.contains(name) ||
            file.declaredClasses.contains(type) ||
            type == 'const' ||
            type == 'factory') {
          continue;
        }
        found.add('R19 · ${file.path} · $name');
      }
    }

    expectRuleArchitecture('R19', found);
  });

  test('R21 · la respuesta se resuelve con .resolve()', () {
    final found = <String>{
      for (final file in files)
        if (!file.path.endsWith('responses_rules.dart'))
          for (final match in RegExp(
            r'\b(?:is|as|case)\s+(Success|Failure)ResponseRule',
          ).allMatches(file.code))
            'R21 · ${file.path} · ${match.group(1)}ResponseRule',
    };

    expectRuleArchitecture('R21', found);
  });
}
