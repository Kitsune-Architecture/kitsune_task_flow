import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_check_dart/kitsune_check_dart.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **La lógica de negocio en la interfaz** (§4.4), con la forma que tiene en
/// Flutter: **un archivo de la interfaz que construye un data rule del
/// dominio, o lo transforma** con un método que devuelve otro (`copyWith`,
/// `with…`), **está editando el dato**, y eso es del núcleo. Leerlo,
/// compararlo o pintarlo, no. **Tampoco llamar a una consulta**, que solo lee,
/// **ni construirlo para pedirle algo al núcleo** (caso F18), por lo que el
/// inventario clasifica como consulta o como petición.
void main() {
  final files = ScanArchitecture.files();

  test('Negocio · la interfaz no construye ni transforma los data rules', () {
    final interface = files.where((file) => file.layer == 'interface').toList();
    expectRuleArchitecture('Negocio', businessIn(interface));
  });

  test('Negocio · la regla ve lo que tiene que ver', () {
    FileArchitecture file(String source) =>
        FileArchitecture(path: 'lib/interface/x.dart', source: source);
    // Los casos usan los data rules del ejemplo, escritos aquí para que la
    // prueba valga copiada en otro proyecto.
    Set<String> businessOf(
      List<FileArchitecture> files, {
      Set<String> allowed = const {},
    }) => businessIn(
      files,
      declared: {'ProjectsDataRule', 'TasksDataRule'},
      allowed: allowed,
    );

    expect(
      businessOf([file('final x = ProjectsDataRule.fromParts(id: 1);')]),
      hasLength(1),
    );
    expect(
      businessOf([
        file(
          'final TasksDataRule task;\nvoid f() => task.copyWith(done: true);',
        ),
      ]),
      hasLength(1),
    );
    expect(
      businessOf([
        file(
          'final List<TasksDataRule> tasks;\n'
          'void f() { final task = tasks[0]; task.copyWith(done: true); }',
        ),
      ]),
      hasLength(1),
    );
    // El `copyWith` de un estilo no es un data rule.
    expect(
      businessOf([
        file('style: theme.textTheme.titleLarge?.copyWith(height: 1)'),
      ]),
      isEmpty,
    );
    // Un patrón se escribe como una construcción, y solo lee.
    expect(
      businessOf([
        file(
          'bool f(Object task) => switch (task) {\n'
          '  TasksDataRule(:final done) => done,\n'
          '  _ => false,\n'
          '};',
        ),
      ]),
      isEmpty,
    );
    // Una petición al núcleo se puede construir; la otra factory del mismo
    // data rule, no.
    expect(
      businessOf(
        [
          file(
            'final at = TasksDataRule.touched(index: 2);\n'
            'final task = TasksDataRule.fromParts(id: 1);',
          ),
        ],
        allowed: {'TasksDataRule.touched'},
      ),
      hasLength(1),
    );
    // Una consulta solo lee: la interfaz la puede llamar.
    expect(
      businessOf(
        [file('final next = TasksDataRule.after(task, tasks);')],
        allowed: {'TasksDataRule.after'},
      ),
      isEmpty,
    );
  });

  test('Negocio · los data rules se leen de core/, sin los enum', () {
    expect(
      declaredDataRulesIn([
        FileArchitecture(
          path: 'lib/core/rules/data/notes/notes_data_rule.dart',
          source:
              'final class NotesDataRule {}\n'
              'sealed class KeyNotesDataRule {}\n'
              'enum StatusNotesDataRule { open }',
        ),
        FileArchitecture(
          path: 'lib/interface/x.dart',
          source: 'class OtherDataRule {}',
        ),
      ]),
      {'NotesDataRule', 'KeyNotesDataRule'},
    );
  });
}

/// Dónde construyen o transforman [files] un data rule de [declared]. Por
/// defecto, [declared] son los que el proyecto declara en `core/rules/data/`.
/// Los miembros de [allowed] (`Tipo.miembro`) no cuentan: por defecto, los que
/// el inventario de `kitsune.json` (`inventory`, R22) clasifica como consulta
/// (solo lee) o como petición al núcleo (caso F18).
Set<String> businessIn(
  List<FileArchitecture> files, {
  Set<String>? declared,
  Set<String>? allowed,
}) {
  declared ??= declaredDataRulesIn(ScanArchitecture.files());
  allowed ??= {
    for (final MapEntry(:key, :value) in KitsuneDeclaration.parse(
      File('kitsune.json').readAsStringSync(),
    ).config.inventory.entries)
      if (value == InventoryKind.query || value == InventoryKind.request)
        key.split(' · ').last,
  };
  if (declared.isEmpty) {
    return {};
  }
  final names = '(?:${declared.join('|')})';
  final single = names + r'\??\s+(\w+)';
  final list = r'(?:List|Iterable)<' + names + r'>\??\s+(\w+)';

  // Los campos de las clases de la interfaz (los estados de las lógicas, los
  // parámetros de las piezas) que guardan un data rule o una lista de ellos.
  final singleFields = {
    for (final file in files)
      for (final match in RegExp(
        r'\bfinal\s+'
        '$single;',
      ).allMatches(file.code))
        match.group(1)!,
  };
  final listFields = {
    for (final file in files)
      for (final match in RegExp(
        r'\bfinal\s+'
        '$list;',
      ).allMatches(file.code))
        match.group(1)!,
  };

  final found = <String>{};

  for (final file in files) {
    String at(int offset) =>
        '${file.path}:${ScanArchitecture.lineAt(file.code, offset)}';

    // Construir es llamar a una factory con nombre: el constructor sin nombre
    // de un data rule es privado (R22, que lo vigila otra prueba). Sin el
    // nombre, `TasksDataRule(:final done)` es un patrón, y solo lee.
    for (final match in RegExp(
      r'\b' + names + r'\.\w+\(',
    ).allMatches(file.code)) {
      final factory = match.group(0)!.substring(0, match.group(0)!.length - 1);
      if (!allowed.contains(factory)) {
        found.add('Negocio · ${at(match.start)} · ${match.group(0)}');
      }
    }

    // Quién guarda un data rule en este archivo: lo declarado con su tipo, lo
    // que sale de un estado, y cada elemento de una lista de ellos.
    final lists = {
      ...listFields,
      for (final match in RegExp(r'\b' + list).allMatches(file.code))
        match.group(1)!,
    };
    final holders = {
      for (final match in RegExp(r'\b' + single).allMatches(file.code))
        match.group(1)!,
      for (final match in RegExp(r':final\s+(\w+)').allMatches(file.code))
        if (singleFields.contains(match.group(1))) match.group(1)!,
      for (final name in lists)
        for (final match in RegExp(
          r'\bfinal\s+(\w+)\s*=\s*' +
              name +
              r'\[|\bfor\s*\(final\s+(\w+)\s+in\s+' +
              name +
              r'\b',
        ).allMatches(file.code))
          match.group(1) ?? match.group(2)!,
    };

    for (final holder in holders) {
      for (final match in RegExp(
        r'\b' + holder + r'[!?]?\.(copyWith|with[A-Z]\w*)\(',
      ).allMatches(file.code)) {
        found.add('Negocio · ${at(match.start)} · $holder.${match.group(1)}');
      }
    }
  }

  return found;
}

/// **Los data rules del dominio que el proyecto declara** en
/// `core/rules/data/`: sus clases, que la interfaz solo lee. Los `enum` no
/// están —los códigos de los fallos, los estados—: son valores que la interfaz
/// compara, no datos que construya.
Set<String> declaredDataRulesIn(List<FileArchitecture> files) => {
  for (final file in files)
    if (file.path.startsWith('lib/core/rules/data/'))
      for (final match in RegExp(
        r'^(?:(?:abstract|final|sealed|base|interface)\s+)*class\s+(\w+DataRule)\b',
        multiLine: true,
      ).allMatches(file.code))
        match.group(1)!,
};
