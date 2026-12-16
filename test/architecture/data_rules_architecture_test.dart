import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'inventory_architecture.dart';
import 'scan_architecture.dart';

/// **Un data rule es solo estructura de datos** (R22).
///
/// Lo que se lee en el texto: que no tenga constructor público sin nombre, y
/// que cada `static` y cada factory con cuerpo estén clasificados en el
/// inventario. Si algo **decide**, no se lee: lo contesta quien lo añade al
/// inventario.
void main() {
  const data = 'lib/core/rules/data/';
  final files = [
    for (final file in ScanArchitecture.files())
      if (file.path.startsWith(data)) file,
  ];

  test('R22 · un data rule no tiene constructor público sin nombre', () {
    final found = <String>{
      for (final file in files)
        for (final type in TypeDataArchitecture.allIn(file))
          if (type.isClass &&
              RegExp(
                '^  (?:const\\s+)?${type.name}\\s*\\(',
                multiLine: true,
              ).hasMatch(type.body))
            '${file.path} · ${type.name}()',
    };

    expectNoFaultsArchitecture('R22', found);
  });

  test('R22 · cada static y cada factory con cuerpo está clasificado', () {
    final found = <String>{
      for (final file in files)
        for (final type in TypeDataArchitecture.allIn(file))
          for (final member in type.members) '${file.path} · $member',
    };

    expect(
      inventoryDataArchitecture.keys.toSet().difference(found).toList()..sort(),
      isEmpty,
      reason: 'Entradas del inventario que ya no existen: bórralas.',
    );
    expectRuleArchitecture('R22', {
      for (final key in found)
        if (!inventoryDataArchitecture.containsKey(key)) 'R22 · $key',
    });
  });

  test('R22 · lo que se clasifica: la regla ve lo que tiene que ver', () {
    final [type] = TypeDataArchitecture.allIn(
      FileArchitecture(
        path: '${data}notes/notes_data_rule.dart',
        source:
            'class NotesDataRule {\n'
            '  const NotesDataRule._({required this.text});\n'
            '  factory NotesDataRule.fromParts({required String text}) {\n'
            '    return NotesDataRule._(text: text);\n'
            '  }\n'
            '  static int lengthOf(String text) => text.length;\n'
            '  final String text;\n'
            '  bool get isEmpty => text.isEmpty;\n'
            '  NotesDataRule copyWith({String? text}) => this;\n'
            '  int charAfter(int offset) => offset + 1;\n'
            '  @override\n'
            '  String toString() => text;\n'
            '  @override\n'
            '  bool operator ==(Object other) => false;\n'
            '}',
      ),
    );

    // Un método con parámetros puede decidir como un `static`; un getter,
    // `copyWith` y lo que sobrescribe, no se clasifican.
    expect(type.members.toSet(), {
      'NotesDataRule.lengthOf',
      'NotesDataRule.fromParts',
      'NotesDataRule.charAfter',
    });
  });
}

/// Un tipo declarado en un archivo de `data/`, con su cuerpo.
class TypeDataArchitecture {
  /// Constructor.
  TypeDataArchitecture({
    required this.name,
    required this.isClass,
    required this.body,
  });

  /// Nombre.
  final String name;

  /// Si es una clase (y no un `enum`).
  final bool isClass;

  /// El cuerpo, entre sus llaves.
  final String body;

  /// Los tipos de [file].
  static List<TypeDataArchitecture> allIn(FileArchitecture file) => [
    for (final match in RegExp(
      r'^(?:(?:abstract|final|sealed|base|interface)\s+)*(class|enum)\s+(\w+)[^{;]*\{',
      multiLine: true,
    ).allMatches(file.code))
      TypeDataArchitecture(
        name: match.group(2)!,
        isClass: match.group(1) == 'class',
        body: file.code.substring(
          match.end - 1,
          _closing(file.code, match.end - 1),
        ),
      ),
  ];

  /// Sus `static` con cuerpo, sus factories que no redirigen y sus métodos con
  /// parámetros salvo `copyWith`, como `Tipo.miembro`. **Un método con
  /// parámetros puede decidir igual que un `static`**, así que también se
  /// clasifica; `copyWith` no, porque R22 lo nombra.
  late final List<String> members = [
    for (final match in RegExp(
      r'^  (?=\w)(?!static\b|factory\b|const\b|final\b|late\b|external\b)'
      r'[\w<>?, ]+?\s+(\w+)\s*(?:<[^>]*>)?\(\s*[^)\s]',
      multiLine: true,
    ).allMatches(body))
      if (match.group(1) != 'copyWith' && match.group(1) != 'operator')
        '$name.${match.group(1)}',
    for (final match in RegExp(
      r'^  static\s+(?!const\b|final\b)[\w<>?, ]*?\b(\w+)\s*[(=]',
      multiLine: true,
    ).allMatches(body))
      '$name.${match.group(1)}',
    for (final match in RegExp(
      r'^  (?:const\s+)?factory\s+\w+(?:<[^>]*>)?(?:\.(\w+))?\s*\(',
      multiLine: true,
    ).allMatches(body))
      if (!_redirects(body, match.end - 1)) '$name.${match.group(1) ?? 'new'}',
  ];

  /// Una factory que redirige (`= Otro;`) no tiene cuerpo propio.
  static bool _redirects(String code, int open) {
    var i = _closing(code, open) + 1;
    while (i < code.length && code[i].trim().isEmpty) {
      i++;
    }
    return code.startsWith('=', i) && !code.startsWith('=>', i);
  }

  /// La posición del cierre que empareja la apertura en [open].
  static int _closing(String code, int open) {
    final opening = code[open];
    final closing = const {'(': ')', '{': '}', '[': ']'}[opening]!;
    var depth = 0;
    for (var i = open; i < code.length; i++) {
      final char = code[i];
      if (char == "'" || char == '"') {
        i = code.indexOf(char, i + 1);
        if (i < 0) {
          return code.length - 1;
        }
        continue;
      }
      if (char == opening) {
        depth++;
      } else if (char == closing && --depth == 0) {
        return i;
      }
    }
    return code.length - 1;
  }
}
