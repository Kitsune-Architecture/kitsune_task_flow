import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Los nombres** (§6.3).
void main() {
  final files = ScanArchitecture.files();

  test('§6.3 · una clase auxiliar no lleva el sufijo de un elemento', () {
    // El sufijo afirma que la clase ES ese elemento, y una auxiliar no lo es.
    final suffix = RegExp(
      r'(?:ServiceUse|ServiceRule|DataRule|PolicyRule|ConsumerRule|AdapterUse|OriginUse|ResponseRule|Infra)$',
    );
    final found = <String>{
      for (final file in files)
        for (final name in file.declaredTypes)
          if (name.startsWith('_') && suffix.hasMatch(name))
            '§6.3 · ${file.path} · $name',
    };

    expectRuleArchitecture('§6.3', found);
  });
}
