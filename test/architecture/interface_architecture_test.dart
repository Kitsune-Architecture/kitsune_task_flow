import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'inventory_architecture.dart';
import 'scan_architecture.dart';

/// **La lógica de negocio en la interfaz** (§4.4), con la forma que tiene en
/// Flutter: **un archivo de la interfaz que construye un data rule del
/// dominio, o lo transforma** con un método que devuelve otro (`copyWith`,
/// `with…`), **está editando el dato**, y eso es del núcleo. Leerlo,
/// compararlo o pintarlo, no. **Tampoco construirlo para pedirle algo al
/// núcleo** (caso F18), por una factory que el inventario clasifica como
/// petición.
void main() {
  final files = ScanArchitecture.files();

  test('Negocio · la interfaz no construye ni transforma los data rules', () {
    final interface = files.where((file) => file.layer == 'interface').toList();
    expectRuleArchitecture('Negocio', businessIn(interface));
  });

  test('Negocio · la regla ve lo que tiene que ver', () {
    FileArchitecture file(String source) =>
        FileArchitecture(path: 'lib/interface/x.dart', source: source);

    expect(
      businessIn([file('final x = ProjectsDataRule.fromParts(id: 1);')]),
      hasLength(1),
    );
    expect(
      businessIn([
        file(
          'final TasksDataRule task;\nvoid f() => task.copyWith(done: true);',
        ),
      ]),
      hasLength(1),
    );
    expect(
      businessIn([
        file(
          'final List<TasksDataRule> tasks;\n'
          'void f() { final task = tasks[0]; task.copyWith(done: true); }',
        ),
      ]),
      hasLength(1),
    );
    // El `copyWith` de un estilo no es un data rule.
    expect(
      businessIn([
        file('style: theme.textTheme.titleLarge?.copyWith(height: 1)'),
      ]),
      isEmpty,
    );
    // Un patrón se escribe como una construcción, y solo lee.
    expect(
      businessIn([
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
      businessIn(
        [
          file(
            'final at = TasksDataRule.touched(index: 2);\n'
            'final task = TasksDataRule.fromParts(id: 1);',
          ),
        ],
        requests: {'TasksDataRule.touched'},
      ),
      hasLength(1),
    );
  });
}

/// Dónde construyen o transforman [files] un data rule declarado. Las
/// factories de [requests] (`Tipo.factory`) no cuentan: son peticiones al
/// núcleo, y por defecto son las que el inventario clasifica así.
Set<String> businessIn(List<FileArchitecture> files, {Set<String>? requests}) {
  requests ??= {
    for (final MapEntry(:key, :value) in inventoryDataArchitecture.entries)
      if (value == KindInventoryArchitecture.request) key.split(' · ').last,
  };
  final names = '(?:${_declaredDataRules.join('|')})';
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
      if (!requests.contains(factory)) {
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

/// **Los data rules del dominio que el proyecto declara**: los que la interfaz
/// solo lee. Los códigos de los fallos no están: son valores que la interfaz
/// compara, no datos que edite.
const Set<String> _declaredDataRules = {'ProjectsDataRule', 'TasksDataRule'};
