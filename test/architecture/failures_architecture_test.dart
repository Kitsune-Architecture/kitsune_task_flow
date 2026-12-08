import 'package:flutter_test/flutter_test.dart';

import 'scan_architecture.dart';

/// **El fallo no lleva frases para personas** (§5.3 y §8.4): las tres reglas
/// de la Base y una de Flutter.
void main() {
  final files = ScanArchitecture.files();

  test('Fallos · la interfaz no lee el mensaje de un fallo', () {
    expect(
      [
        for (final file in files)
          if (file.layer == 'interface')
            ...messageReadsIn(file.path, file.code),
      ],
      isEmpty,
      reason:
          'La frase de un fallo la escribe FailuresHelperShared.sentence a '
          'partir de su tipo y su clave; el mensaje es técnico, para el registro.',
    );
  });

  test('Fallos · un fallo de core/ no lleva texto escrito', () {
    expect(
      [
        for (final file in files)
          if (file.layer == 'core') ...writtenFailuresIn(file.path, file.code),
      ],
      isEmpty,
      reason:
          'Un fallo dice por qué con su tipo o con su clave; sus datos van en '
          'los campos de un tipo refinado, y la excepción, al registro.',
    );
  });

  test('Fallos · core/ no tiene literales en el idioma de la persona', () {
    expect(
      [
        for (final file in files)
          if (file.layer == 'core') ...personLiteralsIn(file.path, file.code),
      ],
      isEmpty,
      reason:
          'Lo que lee la persona lo escribe la interfaz. Si es contenido del '
          'proyecto, se declara en _declaredLiterals con su porqué.',
    );
  });

  test('Fallos · cada código de un dominio tiene su camino a la interfaz', () {
    final helper = files
        .singleWhere(
          (file) => file.path.endsWith('/failures_helper_shared.dart'),
        )
        .code;

    expect(
      keysWithoutWay(files.map((file) => file.code), helper),
      isEmpty,
      reason: 'Añade el enum a FailuresHelperShared.ofKey, con sus frases.',
    );
  });

  test('Fallos · las reglas ven lo que tienen que ver', () {
    // Cada regla, con el código que la rompe, tiene que verlo.
    expect(
      messageReadsIn(
        'lib/interface/x.dart',
        'onFailure: (failure) => failure.message,',
      ),
      hasLength(1),
    );
    expect(
      messageReadsIn('lib/interface/x.dart', 'Text(state.failure.message)'),
      hasLength(1),
    );
    expect(
      messageReadsIn(
        'lib/interface/x.dart',
        'const ConflictFailuresResponseRule.keyed(key);',
      ),
      isEmpty,
    );
    expect(
      writtenFailuresIn(
        'lib/core/uses/x.dart',
        "return const ConflictFailuresResponseRule('Ya existe');",
      ),
      hasLength(1),
    );
    expect(
      writtenFailuresIn(
        'lib/core/uses/x.dart',
        'InfrastructureFailuresResponseRule(error.toString())',
      ),
      hasLength(1),
    );
    expect(
      writtenFailuresIn(
        'lib/core/uses/x.dart',
        'TooLongValidationFailuresResponseRule(key, limit: 120)',
      ),
      isEmpty,
    );
    expect(
      personLiteralsIn(
        'lib/core/rules/policies/x.dart',
        "static String? problemOf() => 'El nombre está vacío';",
      ),
      hasLength(1),
    );
    expect(
      personLiteralsIn(
        'lib/core/rules/policies/x.dart',
        FileArchitecture(
          path: 'lib/core/rules/policies/x.dart',
          source: "  // 'Un comentario en español: está permitido'",
        ).code,
      ),
      isEmpty,
    );
    expect(
      keysWithoutWay([
        'enum KeyPlanetsDataRule implements KeyFailuresResponseRule {',
      ], 'KeyProjectsDataRule() => _projects(key),'),
      ['KeyPlanetsDataRule'],
    );
  });
}

/// Dónde lee [code] el `message` de un fallo, o una constante de la taxonomía.
List<String> messageReadsIn(String path, String code) {
  final leaks = <String>[];
  final names = {
    for (final match in RegExp(
      r'onFailure:\s*\((\w+)\)|\w*FailuresResponseRule\??\s+(\w+)\s*[=;,)]',
    ).allMatches(code))
      match.group(1) ?? match.group(2)!,
  };

  for (final name in names) {
    for (final match in RegExp('\\b$name[!?]?\\.message\\b').allMatches(code)) {
      leaks.add(
        '$path:${ScanArchitecture.lineAt(code, match.start)} · $name.message',
      );
    }
  }
  for (final match in RegExp(r'\.failure[!?]?\.message\b').allMatches(code)) {
    leaks.add(
      '$path:${ScanArchitecture.lineAt(code, match.start)} · .failure.message',
    );
  }
  for (final match in RegExp(
    r'\b\w*FailuresResponseRule\.(?!keyed\b)(\w+)',
  ).allMatches(code)) {
    leaks.add(
      '$path:${ScanArchitecture.lineAt(code, match.start)} · ${match.group(0)}',
    );
  }

  return leaks;
}

/// Dónde construye [code] un fallo con texto: un literal, un `toString()` o el
/// `.message` de lo capturado.
List<String> writtenFailuresIn(String path, String code) {
  final leaks = <String>[];

  if (path.startsWith('lib/core/rules/responses/')) {
    for (final match in RegExp(r'static const String \w+').allMatches(code)) {
      leaks.add(
        '$path:${ScanArchitecture.lineAt(code, match.start)} · una constante de texto en la taxonomía',
      );
    }
    return leaks;
  }

  for (final match in RegExp(
    r'\b\w*FailuresResponseRule(?:\.\w+)?\(',
  ).allMatches(code)) {
    final arguments = _argumentsFrom(code, match.end);
    if (arguments.contains("'") ||
        arguments.contains('"') ||
        arguments.contains('toString()') ||
        RegExp(r'\.message\b').hasMatch(arguments)) {
      leaks.add(
        '$path:${ScanArchitecture.lineAt(code, match.start)} · texto en un fallo',
      );
    }
  }

  return leaks;
}

/// Los literales de [code] **en el idioma de quien usa el sistema**, fuera de
/// los declarados. En un proyecto en español se reconocen por sus letras.
List<String> personLiteralsIn(String path, String code) => [
  for (final match in _literal.allMatches(code))
    if (_person.hasMatch(match.group(0)!) &&
        !(_declaredLiterals[path]?.contains(
              match.group(0)!.substring(1, match.group(0)!.length - 1),
            ) ??
            false))
      '$path:${ScanArchitecture.lineAt(code, match.start)} · ${match.group(0)}',
];

/// Los `enum` de códigos que el ayudante de los fallos no resuelve.
List<String> keysWithoutWay(Iterable<String> codes, String helper) => [
  for (final code in codes)
    for (final match in RegExp(
      r'enum (Key\w+DataRule) implements KeyFailuresResponseRule',
    ).allMatches(code))
      if (!helper.contains('${match.group(1)}() =>')) match.group(1)!,
];

/// **Los literales de `core/` en el idioma de la persona que están bien**,
/// archivo por archivo y cada uno con su porqué: el contenido del proyecto,
/// que la persona edita y lleva el idioma del proyecto, no el de la interfaz.
/// El ejemplo no tiene ninguno.
const Map<String, Set<String>> _declaredLiterals = {};

final RegExp _literal = RegExp(
  r"'(?:[^'\\\n]|\\.)*'"
  r'|"(?:[^"\\\n]|\\.)*"',
);

final RegExp _person = RegExp('[áéíóúÁÉÍÓÚñÑüÜ¿¡«»]');

String _argumentsFrom(String code, int start) {
  var depth = 1;
  for (var i = start; i < code.length; i++) {
    if (code[i] == '(') {
      depth++;
    } else if (code[i] == ')' && --depth == 0) {
      return code.substring(start, i);
    }
  }
  return code.substring(start);
}
