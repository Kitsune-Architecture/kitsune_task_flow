import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Cada código de un fallo tiene su camino a la interfaz** (*Los fallos: la
/// clave y la frase*, de Kitsune para pantallas): una prueba de las que
/// recomienda la forma. Que la interfaz no lea el mensaje de un fallo y que un
/// fallo de `core/` no lleve texto escrito (§5.3) lo comprueba la herramienta
/// de la Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('Fallos · cada código de un dominio tiene su camino a la interfaz', () {
    final helper = files
        .singleWhere(
          (file) => file.path.endsWith('/failures_helper_shared.dart'),
        )
        .code;

    expectNoneArchitecture(
      keysWithoutWay(files.map((file) => file.code), helper),
      'Añade el enum a FailuresHelperShared.ofKey, con sus frases.',
    );
  });

  test('Fallos · la regla ve lo que tiene que ver', () {
    // Un enum de códigos que el ayudante no resuelve, y uno que sí.
    expect(
      keysWithoutWay([
        'enum KeyPlanetsDataRule implements KeyFailuresResponseRule {',
        'enum KeyProjectsDataRule implements KeyFailuresResponseRule {',
      ], 'KeyProjectsDataRule() => _projects(key),'),
      ['KeyPlanetsDataRule'],
    );
  });
}

/// Los `enum` de códigos que el ayudante de los fallos no resuelve.
List<String> keysWithoutWay(Iterable<String> codes, String helper) => [
  for (final code in codes)
    for (final match in RegExp(
      r'enum (Key\w+DataRule) implements KeyFailuresResponseRule',
    ).allMatches(code))
      if (!helper.contains('${match.group(1)}() =>')) match.group(1)!,
];
